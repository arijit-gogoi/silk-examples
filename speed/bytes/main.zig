// Counts one letter in a 16 MiB buffer of pseudo-random lowercase letters, PASSES times with a
// different letter each pass: a plain scalar loop over bytes, which the compiler vectorizes.
// Prints the total count.
const std = @import("std");

const size = 16777216;
const passes: u32 = 20;

fn countByte(text: []const u8, needle: u8) u64 {
    var count: u64 = 0;
    for (text) |b| count += @intFromBool(b == needle);
    return count;
}

pub fn main() !void {
    const text = try std.heap.page_allocator.alloc(u8, size);
    defer std.heap.page_allocator.free(text);
    var x: u32 = 7;
    for (text) |*b| {
        x = x *% 1664525 +% 1013904223;
        b.* = 97 + @as(u8, @intCast((x >> 24) % 26));
    }
    var total: u64 = 0;
    for (0..passes) |p| total += countByte(text, 97 + @as(u8, @intCast(p % 26)));
    std.debug.print("{d}\n", .{total});
}
