//! Comptime: run the program while it is being built.
const std = @import("std");

const table_size = 8;

/// The squares of the first numbers, ready before the program starts.
const squares = makeSquares();

fn makeSquares() [table_size]u32 {
    var table: [table_size]u32 = undefined;
    for (&table, 0..) |*cell, index| cell.* = index * index;
    return table;
}

/// The n-th Fibonacci number.
fn fibonacci(number: u32) u64 {
    if (number < 2) return number;
    return fibonacci(number - 1) + fibonacci(number - 2);
}

const tenth = fibonacci(10);

comptime {
    if (tenth != 55) @compileError("fibonacci is wrong");
}

/// Repeats a text. The size of the answer is part of its type.
fn repeat(comptime text: []const u8, comptime times: usize) *const [text.len * times]u8 {
    const result = comptime filled: {
        var copies: [text.len * times]u8 = undefined;
        for (0..times) |index| {
            @memcpy(copies[index * text.len ..][0..text.len], text);
        }
        break :filled copies;
    };
    return &result;
}

/// A whole number of bits, with a type chosen by the caller.
fn bitsOf(comptime T: type) u16 {
    return @bitSizeOf(T);
}

/// The power of a number. The compiler writes one multiplication per turn.
fn power(base: u64, comptime exponent: u32) u64 {
    var result: u64 = 1;
    inline for (0..exponent) |_| result *= base;
    return result;
}

pub fn main() void {
    std.debug.print("table: {any}\n", .{squares});
    std.debug.print("fibonacci(10): {d}\n", .{tenth});
    std.debug.print("{s}\n", .{repeat("ab", 3)});
    std.debug.print("bits of i32: {d}\n", .{bitsOf(i32)});
    std.debug.print("2 to the power of 10: {d}\n", .{power(2, 10)});
}
