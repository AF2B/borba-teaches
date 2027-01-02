//! Two threads change the same number without any care. This is wrong.
const std = @import("std");

var counter: u32 = 0;

fn add() void {
    for (0..10_000) |_| counter += 1;
}

pub fn main() !void {
    const other = try std.Thread.spawn(.{}, add, .{});
    add();
    other.join();
    std.debug.print("{d}\n", .{counter});
}
