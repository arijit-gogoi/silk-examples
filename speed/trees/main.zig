// Binary trees (the Benchmarks Game algorithm): millions of small heap allocations and frees.
// Each node is created with allocator.create and freed one at a time with allocator.destroy,
// through Zig's general-purpose std.heap.smp_allocator. Prints the sum of the node counts.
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

fn destroy(a: std.mem.Allocator, n: *Node) void {
    if (n.left) |l| destroy(a, l);
    if (n.right) |r| destroy(a, r);
    a.destroy(n);
}

fn countAndFree(a: std.mem.Allocator, n: *Node) u64 {
    const c = count(n);
    destroy(a, n);
    return c;
}

pub fn main() !void {
    const a = std.heap.smp_allocator;
    var total = countAndFree(a, try build(a, max_depth + 1));
    const long_lived = try build(a, max_depth);
    var depth = min_depth;
    while (depth <= max_depth) : (depth += 2) {
        const iterations = @as(u32, 1) << @intCast(max_depth - depth + min_depth);
        for (0..iterations) |_| total += countAndFree(a, try build(a, depth));
    }
    total += countAndFree(a, long_lived);
    std.debug.print("{d}\n", .{total});
}
