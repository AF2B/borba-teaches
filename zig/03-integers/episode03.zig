//! Integers: sizes, limits and what happens at the edge.
const std = @import("std");

const population: u32 = 1_488_920;
const red_mask: u8 = 0b1110_0000;
const letter_a: u8 = 0x41;

/// Adds two small numbers. The program stops when the sum does not fit.
fn add(a: u8, b: u8) u8 {
    return a + b;
}

/// Adds and goes back to zero after the largest value.
fn addWrapping(a: u8, b: u8) u8 {
    return a +% b;
}

/// Adds and stays at the largest value.
fn addSaturating(a: u8, b: u8) u8 {
    return a +| b;
}

/// Adds and says with an error when the sum does not fit.
fn addChecked(a: u8, b: u8) error{Overflow}!u8 {
    return std.math.add(u8, a, b);
}

/// Whether a number divides another one without a remainder.
fn divides(divisor: u32, number: u32) bool {
    return number % divisor == 0;
}

/// Divides and rounds towards zero.
fn halve(number: i32) i32 {
    return @divTrunc(number, 2);
}

pub fn main() void {
    std.debug.print("habitantes: {d}\n", .{population});
    std.debug.print("máscara: {d}, letra: {c}\n", .{ red_mask, letter_a });
    std.debug.print("250 + 5 = {d}\n", .{add(250, 5)});
    std.debug.print("250 +% 10 = {d}\n", .{addWrapping(250, 10)});
    std.debug.print("250 +| 10 = {d}\n", .{addSaturating(250, 10)});
    std.debug.print("250 + 10 = {any}\n", .{addChecked(250, 10)});
    std.debug.print("3 divide 12: {any}\n", .{divides(3, 12)});
    std.debug.print("metade de -7: {d}\n", .{halve(-7)});
}
