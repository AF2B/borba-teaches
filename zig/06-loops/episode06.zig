//! Loops: while, for and how to leave them.
const std = @import("std");

const scores = [_]u32{ 7, 3, 9, 5 };
const names = [_][]const u8{ "Ana", "Bia", "Caio", "Davi" };

/// The sum of all the numbers from 1 to the limit.
fn sumUpTo(limit: u32) u32 {
    var sum: u32 = 0;
    var number: u32 = 1;
    while (number <= limit) : (number += 1) {
        sum += number;
    }
    return sum;
}

/// The sum of a list.
fn sumAll(numbers: []const u32) u32 {
    var sum: u32 = 0;
    for (numbers) |number| {
        sum += number;
    }
    return sum;
}

/// Shows each name with its score.
fn showScores() void {
    for (names, scores, 1..) |name, score, place| {
        std.debug.print("{d}. {s}: {d}\n", .{ place, name, score });
    }
}

/// The sum of the even numbers.
fn sumEven(numbers: []const u32) u32 {
    var sum: u32 = 0;
    for (numbers) |number| {
        if (number % 2 != 0) continue;
        sum += number;
    }
    return sum;
}

/// Whether a number is in the list.
fn contains(numbers: []const u32, wanted: u32) bool {
    return for (numbers) |number| {
        if (number == wanted) break true;
    } else false;
}

/// The first two numbers, from 1 to 9, whose product is the wanted one.
fn findFactors(wanted: u32) ?[2]u32 {
    return outer: for (1..10) |a| {
        for (1..10) |b| {
            if (a * b == wanted) break :outer .{ @intCast(a), @intCast(b) };
        }
    } else null;
}

/// The product of all the numbers from 1 to the limit.
fn factorial(limit: u64) u64 {
    if (limit == 0) return 1;
    return limit * factorial(limit - 1);
}

pub fn main() void {
    std.debug.print("1 + 2 + ... + 100 = {d}\n", .{sumUpTo(100)});
    std.debug.print("soma: {d}\n", .{sumAll(&scores)});
    showScores();
    std.debug.print("tem 9? {any}\n", .{contains(&scores, 9)});
    std.debug.print("5! = {d}\n", .{factorial(5)});
}
