//! Shows how it was built.
const std = @import("std");
const builtin = @import("builtin");

pub fn main() void {
    std.debug.print("{t}\n", .{builtin.mode});
}
