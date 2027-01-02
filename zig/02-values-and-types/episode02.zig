//! Values and types: what each value is, and who decides it.
const std = @import("std");

const city = "Recife";
const answer: u8 = 42;
const half: f64 = 0.5;
const is_open: bool = true;

/// The price with a fixed fee on top.
fn addFee(price: u32) u32 {
    const fee = 5;
    return price + fee;
}

/// Gives a name its value only after a choice.
fn label(is_big: bool) []const u8 {
    // SAFETY: both branches below fill it before anyone reads it.
    var text: []const u8 = undefined;
    if (is_big) {
        text = "large";
    } else {
        text = "small";
    }
    return text;
}

pub fn main() void {
    std.debug.print("{s}, {d}, {d}, {any}\n", .{ city, answer, half, is_open });
    std.debug.print("{s} takes {d} byte\n", .{
        @typeName(@TypeOf(answer)),
        @sizeOf(@TypeOf(answer)),
    });
    std.debug.print("with the fee: {d}\n", .{addFee(100)});
    std.debug.print("{s}\n", .{label(true)});
}
