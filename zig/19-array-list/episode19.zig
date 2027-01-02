//! ArrayList: an array that grows.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// The even numbers of a list. The caller frees it.
fn evens(allocator: Allocator, numbers: []const u32) Allocator.Error![]u32 {
    var found: std.ArrayList(u32) = .empty;
    errdefer found.deinit(allocator);

    for (numbers) |number| {
        if (number % 2 == 0) try found.append(allocator, number);
    }
    return found.toOwnedSlice(allocator);
}

/// Each number times two. The size is known, so it asks for memory once.
/// The caller frees it.
fn doubles(allocator: Allocator, numbers: []const u32) Allocator.Error![]u32 {
    var found: std.ArrayList(u32) = try .initCapacity(allocator, numbers.len);
    for (numbers) |number| found.appendAssumeCapacity(number * 2);
    return found.toOwnedSlice(allocator);
}

/// How many times the list moves to a larger place while it grows.
fn countMoves(allocator: Allocator, amount: u32) Allocator.Error!u32 {
    var list: std.ArrayList(u32) = .empty;
    defer list.deinit(allocator);

    var moves: u32 = 0;
    for (0..amount) |number| {
        const before = list.capacity;
        try list.append(allocator, @intCast(number));
        if (list.capacity != before) moves += 1;
    }
    return moves;
}

/// A text with a comma between the words. The caller frees it.
fn joinWords(
    allocator: Allocator,
    words: []const []const u8,
) Allocator.Error![]u8 {
    var text: std.ArrayList(u8) = .empty;
    errdefer text.deinit(allocator);

    for (words, 0..) |word, index| {
        if (index > 0) try text.appendSlice(allocator, ", ");
        try text.print(allocator, "{s}", .{word});
    }
    return text.toOwnedSlice(allocator);
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var cart: std.ArrayList([]const u8) = .empty;
    defer cart.deinit(gpa);
    try cart.append(gpa, "pão");
    try cart.append(gpa, "café");
    std.debug.print("itens: {d}, último: {s}\n", .{ cart.items.len, cart.last().? });

    const even = try evens(gpa, &.{ 1, 2, 3, 4 });
    defer gpa.free(even);
    std.debug.print("pares: {any}\n", .{even});

    const line = try joinWords(gpa, cart.items);
    defer gpa.free(line);
    std.debug.print("{s}\n", .{line});

    std.debug.print("mudanças em 1000: {d}\n", .{try countMoves(gpa, 1000)});
}
