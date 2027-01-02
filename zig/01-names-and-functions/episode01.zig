//! Names and functions: the smallest pieces of a Zig program.
const std = @import("std");

const price = 12;
const minimum_age: u8 = 18;

/// Multiplies a number by two.
fn double(number: i32) i32 {
    return number * 2;
}

/// Adds two numbers.
fn add(a: i32, b: i32) i32 {
    return a + b;
}

/// The cost of some units of a product, delivery included.
fn total(unit_price: i32, amount: i32) i32 {
    const delivery = 5;
    return unit_price * amount + delivery;
}

/// Counts up to two, one step at a time.
fn countTwice() i32 {
    var counter: i32 = 0;
    counter += 1;
    counter += 1;
    return counter;
}

/// Shows a greeting. It has nothing to give back.
fn greet(name: []const u8) void {
    std.debug.print("Hello, {s}!\n", .{name});
}

pub fn main() void {
    greet("Ana");
    std.debug.print("double of 5: {d}\n", .{double(5)});
    std.debug.print("total: {d}\n", .{total(price, 3)});
    std.debug.print("counter: {d}\n", .{countTwice()});
    std.debug.print("minimum age: {d}\n", .{minimum_age});
}
