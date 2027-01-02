//! Arrays: a fixed number of items, side by side in memory.
const std = @import("std");

const week_days = 7;

const scores = [4]u32{ 7, 3, 9, 5 };
const letters = [_]u8{ 'a', 'b', 'c' };
const board = [2][3]u8{
    .{ 1, 2, 3 },
    .{ 4, 5, 6 },
};

/// Reads one item.
fn itemAt(numbers: [4]u32, index: usize) u32 {
    return numbers[index];
}

/// A copy with the first item changed.
fn withFirst(numbers: [4]u32, first: u32) [4]u32 {
    var copy = numbers;
    copy[0] = first;
    return copy;
}

/// Doubles each item where it is.
fn doubleAll(numbers: *[4]u32) void {
    for (numbers) |*number| {
        number.* *= 2;
    }
}

/// How many times each digit appears in a text.
fn countDigits(text: []const u8) [10]u32 {
    var counts: [10]u32 = @splat(0);
    for (text) |letter| {
        if (letter >= '0' and letter <= '9') counts[letter - '0'] += 1;
    }
    return counts;
}

/// The sum of a board with two rows and three columns.
fn sumBoard(rows: [2][3]u8) u32 {
    var sum: u32 = 0;
    for (rows) |row| {
        for (row) |cell| sum += cell;
    }
    return sum;
}

pub fn main() void {
    const closed: [week_days]bool = @splat(false);
    var doubled = scores;
    doubleAll(&doubled);

    std.debug.print("dias: {d}, letras: {d}\n", .{ closed.len, letters.len });
    std.debug.print("segunda nota: {d}\n", .{itemAt(scores, 1)});
    std.debug.print("dobro: {any}\n", .{doubled});
    std.debug.print("original: {any}\n", .{scores});
    std.debug.print("dígitos: {any}\n", .{countDigits("2025-01-02")});
    std.debug.print("tabuleiro: {d}\n", .{sumBoard(board)});
}
