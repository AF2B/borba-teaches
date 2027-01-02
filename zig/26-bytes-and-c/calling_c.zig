//! Calls two functions written in C: one of ours and one of the system.
const std = @import("std");

extern fn triple(number: c_int) c_int;
extern "c" fn strlen(text: [*:0]const u8) usize;

pub fn main() void {
    std.debug.print("{d} {d}\n", .{ triple(14), strlen("casa") });
}
