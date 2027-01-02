//! Pointers: the address of a value, and how to use it.
const std = @import("std");

/// Adds one to a number that lives somewhere else.
fn increment(number: *u32) void {
    number.* += 1;
}

/// Exchanges two values.
fn swap(a: *u32, b: *u32) void {
    const saved = a.*;
    a.* = b.*;
    b.* = saved;
}

/// Reads through an address, and promises not to write.
fn twice(number: *const u32) u32 {
    return number.* * 2;
}

/// The address of the larger number, so that the caller can change it.
fn largerOf(a: *u32, b: *u32) *u32 {
    return if (a.* > b.*) a else b;
}

/// Sets every item of an array to zero.
fn clear(numbers: *[3]u32) void {
    for (numbers) |*number| number.* = 0;
}

pub fn main() void {
    var apples: u32 = 3;
    var pears: u32 = 8;

    increment(&apples);
    std.debug.print("apples: {d}\n", .{apples});

    swap(&apples, &pears);
    std.debug.print("swapped: {d} and {d}\n", .{ apples, pears });

    largerOf(&apples, &pears).* = 0;
    std.debug.print("larger one cleared: {d} and {d}\n", .{ apples, pears });

    std.debug.print("double: {d}\n", .{twice(&pears)});
}
