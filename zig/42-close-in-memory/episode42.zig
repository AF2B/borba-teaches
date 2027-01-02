//! Close in memory: the processor reads in lines of 64 bytes.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// How many bytes the processor brings at a time, in most computers.
const line_size = 64;

/// How many lines are read to use `size` bytes at every `step` bytes.
fn linesRead(amount: usize, size: usize, step: usize) usize {
    var lines: usize = 0;
    var next_line: usize = 0;
    for (0..amount) |index| {
        const first = index * step / line_size;
        const last = (index * step + size - 1) / line_size;
        lines += (last + 1) -| @max(first, next_line);
        next_line = @max(next_line, last + 1);
    }
    return lines;
}

pub const Player = struct {
    name: [40]u8,
    id: u64,
    score: u32,
    active: bool,
};

pub const Players = std.MultiArrayList(Player);

/// Adds one field of structs that are side by side.
pub fn sumInStructs(players: []const Player) u64 {
    var sum: u64 = 0;
    for (players) |player| sum += player.score;
    return sum;
}

/// Adds one field that has an array of its own.
pub fn sumInColumn(players: *const Players) u64 {
    var sum: u64 = 0;
    for (players.items(.score)) |score| sum += score;
    return sum;
}

pub const side = 4096;

/// Adds a table one row after the other, as it is in memory.
pub fn sumByRows(table: []const u32) u64 {
    var sum: u64 = 0;
    for (0..side) |row| {
        for (0..side) |column| sum += table[row * side + column];
    }
    return sum;
}

/// Adds the same table one column after the other. Each step jumps a whole row.
pub fn sumByColumns(table: []const u32) u64 {
    var sum: u64 = 0;
    for (0..side) |column| {
        for (0..side) |row| sum += table[row * side + column];
    }
    return sum;
}

const Counter = std.atomic.Value(u64);

/// Two counters on the same line. Two cores dispute it all the time.
pub const Together = struct {
    left: Counter = .init(0),
    right: Counter = .init(0),
};

/// Each counter has a line only for itself.
pub const Apart = struct {
    left: Counter align(std.atomic.cache_line) = .init(0),
    right: Counter align(std.atomic.cache_line) = .init(0),
};

fn addPlayers(allocator: Allocator, amount: u32) Allocator.Error!Players {
    var players: Players = .empty;
    errdefer players.deinit(allocator);
    for (0..amount) |index| {
        try players.append(allocator, .{
            .name = @splat(' '),
            .id = index,
            .score = @intCast(index),
            .active = true,
        });
    }
    return players;
}

test "the two layouts give the same sum" {
    const gpa = std.testing.allocator;
    var players = try addPlayers(gpa, 100);
    defer players.deinit(gpa);

    var structs: [100]Player = undefined;
    for (&structs, 0..) |*player, index| player.* = players.get(index);
    try std.testing.expectEqual(sumInStructs(&structs), sumInColumn(&players));
}

pub fn main(init: std.process.Init) !void {
    std.debug.print("one Player: {d} bytes\n", .{@sizeOf(Player)});
    std.debug.print("lines for a thousand scores: {d} and {d}\n", .{
        linesRead(1000, @sizeOf(u32), @sizeOf(Player)),
        linesRead(1000, @sizeOf(u32), @sizeOf(u32)),
    });

    var players = try addPlayers(init.gpa, 1000);
    defer players.deinit(init.gpa);
    std.debug.print("sum: {d}\n", .{sumInColumn(&players)});
    std.debug.print("counters: {d} and {d} bytes\n", .{ @sizeOf(Together), @sizeOf(Apart) });
}
