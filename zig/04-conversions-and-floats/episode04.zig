//! Conversions between numbers, and numbers with a fraction.
const std = @import("std");

const tolerance = 0.000_001;

/// A small number always fits in a larger type.
fn widen(small: u8) u32 {
    return small;
}

/// Trusts that the number fits. The program stops when it does not.
fn narrow(large: u32) u8 {
    return @intCast(large);
}

/// Keeps the lowest eight bits and drops the others.
fn lowByte(large: u32) u8 {
    return @truncate(large);
}

/// Converts when the number fits.
fn tryNarrow(large: u32) ?u8 {
    return std.math.cast(u8, large);
}

/// The mean of a sum of integers.
fn average(sum: u32, count: u32) f64 {
    const exact_sum: f64 = @floatFromInt(sum);
    const exact_count: f64 = @floatFromInt(count);
    return exact_sum / exact_count;
}

/// The nearest whole number.
fn nearest(number: f64) i32 {
    return @round(number);
}

/// Whether two numbers are close enough to count as equal.
fn isClose(a: f64, b: f64) bool {
    return @abs(a - b) < tolerance;
}

pub fn main() void {
    std.debug.print("200 wider: {d}\n", .{widen(200)});
    std.debug.print("200 narrower: {d}\n", .{narrow(200)});
    std.debug.print("low byte of 300: {d}\n", .{lowByte(300)});
    std.debug.print("300 fits? {any}\n", .{tryNarrow(300) != null});
    std.debug.print("average: {d:.2}\n", .{average(10, 3)});
    std.debug.print("2.5 becomes {d}\n", .{nearest(2.5)});
    std.debug.print("0.1 + 0.2 close to 0.3: {any}\n", .{
        isClose(@as(f64, 0.1) + 0.2, 0.3),
    });
}
