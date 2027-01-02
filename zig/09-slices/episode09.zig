//! Slices: an address and a length, to look at part of a sequence.
const std = @import("std");

const scores = [_]u32{ 7, 3, 9, 5, 8 };

/// The sum of any number of items.
fn sum(numbers: []const u32) u32 {
    var total: u32 = 0;
    for (numbers) |number| total += number;
    return total;
}

/// The items without the first and the last.
fn middle(numbers: []const u32) []const u32 {
    return numbers[1 .. numbers.len - 1];
}

/// Writes the same value in every item.
fn fill(numbers: []u32, value: u32) void {
    for (numbers) |*number| number.* = value;
}

/// The first half of the items.
fn firstHalf(numbers: []const u32) []const u32 {
    return numbers[0..@divTrunc(numbers.len, 2)];
}

/// The largest item. The slice must not be empty.
fn largest(numbers: []const u32) u32 {
    var found = numbers[0];
    for (numbers[1..]) |number| found = @max(found, number);
    return found;
}

pub fn main() void {
    std.debug.print("sum: {d}\n", .{sum(&scores)});
    std.debug.print("middle: {any}\n", .{middle(&scores)});
    std.debug.print("largest: {d}\n", .{largest(&scores)});

    var seats: [5]u32 = @splat(0);
    fill(seats[1..3], 9);
    std.debug.print("seats: {any}\n", .{seats});

    var ordered = scores;
    std.mem.sort(u32, &ordered, {}, std.sort.asc(u32));
    std.debug.print("in order: {any}\n", .{ordered});
}
