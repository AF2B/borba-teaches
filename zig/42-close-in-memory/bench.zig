//! What the distance in memory costs. Run it with: zig run -O ReleaseFast bench.zig
const std = @import("std");

const episode = @import("episode42.zig");

const Io = std.Io;

const rounds = 15;
const player_amount = 1_000_000;
const node_amount = 4_000_000;
const additions = 20_000_000;

pub fn main(init: std.process.Init) !void {
    try compareTables(init.gpa, init.io);
    try comparePlayers(init.gpa, init.io);
    try compareLists(init.gpa, init.io);
    std.debug.print("contadores juntos:    {d} ms\n", .{try addInPairs(episode.Together, init.io)});
    std.debug.print("contadores separados: {d} ms\n", .{try addInPairs(episode.Apart, init.io)});
}

/// The shortest time of some runs, in microseconds.
fn shortest(io: Io, comptime function: anytype, argument: anytype) i64 {
    var best: i64 = std.math.maxInt(i64);
    for (0..rounds) |_| {
        const start = Io.Clock.awake.now(io);
        std.mem.doNotOptimizeAway(function(argument));
        best = @min(best, start.untilNow(io, .awake).toMicroseconds());
    }
    return best;
}

fn compareTables(allocator: std.mem.Allocator, io: Io) !void {
    const table = try allocator.alloc(u32, episode.side * episode.side);
    defer allocator.free(table);
    for (table, 0..) |*cell, index| cell.* = @truncate(index);

    std.debug.print("tabela por linhas:    {d} us\n", .{shortest(io, episode.sumByRows, table)});
    std.debug.print("tabela por colunas:   {d} us\n", .{shortest(io, episode.sumByColumns, table)});
}

fn comparePlayers(allocator: std.mem.Allocator, io: Io) !void {
    const structs = try allocator.alloc(episode.Player, player_amount);
    defer allocator.free(structs);
    var columns: episode.Players = .empty;
    defer columns.deinit(allocator);
    try columns.ensureTotalCapacity(allocator, player_amount);

    for (structs, 0..) |*player, index| {
        player.* = .{
            .name = @splat(' '),
            .id = index,
            .score = @intCast(index),
            .active = true,
        };
        columns.appendAssumeCapacity(player.*);
    }
    std.debug.print("notas em structs:     {d} us\n", .{shortest(io, episode.sumInStructs, structs)});
    std.debug.print("notas em coluna:      {d} us\n", .{shortest(io, episode.sumInColumn, &columns)});
}

const Node = struct { value: u64, next: ?*const Node };

fn sumList(first: ?*const Node) u64 {
    var sum: u64 = 0;
    var next = first;
    while (next) |node| : (next = node.next) sum += node.value;
    return sum;
}

fn sumArray(values: []const u64) u64 {
    var sum: u64 = 0;
    for (values) |value| sum += value;
    return sum;
}

/// The same numbers in an array and in a linked list with its nodes scattered.
fn compareLists(allocator: std.mem.Allocator, io: Io) !void {
    const values = try allocator.alloc(u64, node_amount);
    defer allocator.free(values);
    for (values, 0..) |*value, index| value.* = index;

    const order = try allocator.alloc(u32, node_amount);
    defer allocator.free(order);
    for (order, 0..) |*place, index| place.* = @intCast(index);
    var source: std.Random.DefaultPrng = .init(42);
    source.random().shuffle(u32, order);

    const nodes = try allocator.alloc(Node, node_amount);
    defer allocator.free(nodes);
    for (order, 0..) |place, index| {
        nodes[place] = .{
            .value = index,
            .next = if (index + 1 < order.len) &nodes[order[index + 1]] else null,
        };
    }
    std.debug.print("array:                {d} us\n", .{shortest(io, sumArray, values)});
    std.debug.print("lista espalhada:      {d} us\n", .{
        shortest(io, sumList, @as(?*const Node, &nodes[order[0]])),
    });
}

/// Two threads, each one with its own counter. Returns the time in milliseconds.
fn addInPairs(comptime Pair: type, io: Io) !i64 {
    var pair: Pair = .{};
    const start = Io.Clock.awake.now(io);
    const other = try std.Thread.spawn(.{}, addMany, .{&pair.right});
    addMany(&pair.left);
    other.join();
    return start.untilNow(io, .awake).toMilliseconds();
}

fn addMany(counter: *std.atomic.Value(u64)) void {
    for (0..additions) |_| _ = counter.fetchAdd(1, .monotonic);
}
