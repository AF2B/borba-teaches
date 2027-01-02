//! Ring buffer: a queue that reuses its places.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// A queue with room for a fixed amount of items. It never asks for memory.
fn Ring(comptime T: type, comptime capacity: usize) type {
    return struct {
        const Self = @This();

        places: [capacity]T,
        first: usize,
        len: usize,

        // SAFETY: only the places counted by `len` are read.
        const empty: Self = .{ .places = undefined, .first = 0, .len = 0 };

        /// Puts an item in the end.
        fn push(self: *Self, item: T) error{Full}!void {
            if (self.len == capacity) return error.Full;
            self.pushAssumeCapacity(item);
        }

        /// The same, for who knows that there is room.
        fn pushAssumeCapacity(self: *Self, item: T) void {
            std.debug.assert(self.len < capacity);
            self.places[(self.first + self.len) % capacity] = item;
            self.len += 1;
        }

        /// Takes the oldest item.
        fn pop(self: *Self) ?T {
            if (self.len == 0) return null;
            const item = self.places[self.first];
            self.first = (self.first + 1) % capacity;
            self.len -= 1;
            return item;
        }

        /// Puts an item in the end. When it is full, the oldest one leaves.
        fn pushOver(self: *Self, item: T) void {
            if (self.len == capacity) _ = self.pop();
            self.pushAssumeCapacity(item);
        }
    };
}

/// How many items a list moves when it works as a queue until it is empty.
fn copiesToDrain(allocator: Allocator, amount: usize) Allocator.Error!usize {
    var list: std.ArrayList(u32) = .empty;
    defer list.deinit(allocator);
    try list.appendNTimes(allocator, 0, amount);

    var copies: usize = 0;
    while (list.items.len > 0) {
        _ = list.orderedRemove(0);
        copies += list.items.len;
    }
    return copies;
}

const side = 4;
const Map = [side]*const [side]u8;
const Place = struct { row: usize, column: usize, steps: u32 };

const wall = '#';
const goal = 'E';

/// The fewest steps from the top left corner to the goal of a map.
fn fewestSteps(map: Map) ?u32 {
    var seen: [side][side]bool = @splat(@splat(false));
    var queue: Ring(Place, side * side) = .empty;
    queue.pushAssumeCapacity(.{ .row = 0, .column = 0, .steps = 0 });
    seen[0][0] = true;

    while (queue.pop()) |place| {
        if (map[place.row][place.column] == goal) return place.steps;

        // Below zero, the number wraps and becomes larger than the map.
        const neighbors = [_][2]usize{
            .{ place.row -% 1, place.column },
            .{ place.row + 1, place.column },
            .{ place.row, place.column -% 1 },
            .{ place.row, place.column + 1 },
        };
        for (neighbors) |neighbor| {
            const row, const column = neighbor;
            if (row >= side or column >= side) continue;
            if (seen[row][column] or map[row][column] == wall) continue;
            seen[row][column] = true;
            // Each place enters once, so the queue has room for all.
            queue.pushAssumeCapacity(.{
                .row = row,
                .column = column,
                .steps = place.steps + 1,
            });
        }
    }
    return null;
}

const maze: Map = .{
    "..#.",
    ".#..",
    "...#",
    "#..E",
};

test "the oldest item leaves first, also after the end of the array" {
    var queue: Ring(u32, 3) = .empty;
    var next: u32 = 0;
    for (0..10) |round| {
        try queue.push(@intCast(round * 2));
        try queue.push(@intCast(round * 2 + 1));
        for (0..2) |_| {
            try std.testing.expectEqual(next, queue.pop());
            next += 1;
        }
    }
    try std.testing.expectEqual(null, queue.pop());
}

pub fn main(init: std.process.Init) !void {
    var queue: Ring([]const u8, 3) = .empty;
    try queue.push("ana");
    try queue.push("bia");
    std.debug.print("primeiro: {s}\n", .{queue.pop().?});

    try queue.push("caio");
    try queue.push("davi");
    std.debug.print("cheia: {any}\n", .{queue.push("eva")});

    std.debug.print("cópias: {d}\n", .{try copiesToDrain(init.gpa, 1000)});
    std.debug.print("passos: {?d}\n", .{fewestSteps(maze)});
}
