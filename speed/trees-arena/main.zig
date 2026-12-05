// Binary trees in one reused std.heap.ArenaAllocator: nodes are bump-allocated, nothing is freed
// per node, and after each tree arena.reset(.retain_capacity) keeps the memory for the next one.
// Prints the sum of node counts.
const std = @import("std");

const min_depth: u32 = 4;
const max_depth: u32 = 15;

const Node = struct { left: ?*Node, right: ?*Node };

fn build(a: std.mem.Allocator, depth: u32) !*Node {
    const n = try a.create(Node);
    n.* = if (depth == 0) .{ .left = null, .right = null } else .{ .left = try build(a, depth - 1), .right = try build(a, depth - 1) };
    return n;
}

fn count(n: *const Node) u64 {
    return 1 + (if (n.left) |l| count(l) else 0) + (if (n.right) |r| count(r) else 0);
}

fn tree(arena: *std.heap.ArenaAllocator, depth: u32) !u64 {
    defer _ = arena.reset(.retain_capacity);
    return count(try build(arena.allocator(), depth));
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    var total = try tree(&arena, max_depth + 1);
    var long_arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer long_arena.deinit();
    const long_lived = try build(long_arena.allocator(), max_depth);
    var depth = min_depth;
    while (depth <= max_depth) : (depth += 2) {
        const iterations = @as(u32, 1) << @intCast(max_depth - depth + min_depth);
        for (0..iterations) |_| total += try tree(&arena, depth);
    }
    total += count(long_lived);
    std.debug.print("{d}\n", .{total});
}
