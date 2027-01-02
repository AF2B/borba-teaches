//! Waiting: conditions, semaphores and deadlocks.
const std = @import("std");

const Io = std.Io;

/// A queue between tasks. Who finds it full, or empty, sleeps until it changes.
fn Channel(comptime T: type, comptime capacity: usize) type {
    return struct {
        const Self = @This();

        mutex: Io.Mutex,
        not_empty: Io.Condition,
        not_full: Io.Condition,
        places: [capacity]T,
        first: usize,
        len: usize,

        const empty: Self = .{
            .mutex = .init,
            .not_empty = .init,
            .not_full = .init,
            // SAFETY: only the places counted by `len` are read.
            .places = undefined,
            .first = 0,
            .len = 0,
        };

        fn put(self: *Self, io: Io, item: T) Io.Cancelable!void {
            try self.mutex.lock(io);
            defer self.mutex.unlock(io);

            while (self.len == capacity) try self.not_full.wait(io, &self.mutex);
            self.places[(self.first + self.len) % capacity] = item;
            self.len += 1;
            self.not_empty.signal(io);
        }

        fn take(self: *Self, io: Io) Io.Cancelable!T {
            try self.mutex.lock(io);
            defer self.mutex.unlock(io);

            while (self.len == 0) try self.not_empty.wait(io, &self.mutex);
            const item = self.places[self.first];
            self.first = (self.first + 1) % capacity;
            self.len -= 1;
            self.not_full.signal(io);
            return item;
        }
    };
}

const Numbers = Channel(u32, 2);

fn putMany(io: Io, channel: *Numbers, amount: u32) Io.Cancelable!void {
    for (0..amount) |index| try channel.put(io, @intCast(index + 1));
}

/// Adds the numbers that another task sends through a small queue.
fn sumThrough(io: Io, amount: u32) (Io.Cancelable || Io.ConcurrentError)!u32 {
    var channel: Numbers = .empty;
    var sender = try io.concurrent(putMany, .{ io, &channel, amount });
    defer sender.cancel(io) catch |err| switch (err) {
        error.Canceled => {}, // Nobody wants more numbers.
    };

    var sum: u32 = 0;
    for (0..amount) |_| sum += try channel.take(io);
    return sum;
}

const Shelf = struct {
    mutex: Io.Mutex = .init,
    boxes: u32,
};

/// Moves boxes between two shelves. Both change, or none does.
fn move(
    io: Io,
    from: *Shelf,
    to: *Shelf,
    amount: u32,
) (Io.Cancelable || error{NotEnough})!void {
    std.debug.assert(from != to);
    // Everyone locks in the same order, so nobody waits in a circle.
    const from_first = @intFromPtr(from) < @intFromPtr(to);
    const first, const second = if (from_first) .{ from, to } else .{ to, from };

    try first.mutex.lock(io);
    defer first.mutex.unlock(io);
    try second.mutex.lock(io);
    defer second.mutex.unlock(io);

    if (from.boxes < amount) return error.NotEnough;
    from.boxes -= amount;
    to.boxes += amount;
}

fn moveMany(io: Io, from: *Shelf, to: *Shelf, times: u32) Io.Cancelable!void {
    for (0..times) |_| {
        move(io, from, to, 1) catch |err| switch (err) {
            error.NotEnough => continue,
            error.Canceled => |canceled| return canceled,
        };
    }
}

/// Two tasks move boxes in opposite directions. Returns how many boxes remain.
fn moveBothWays(io: Io, times: u32) (Io.Cancelable || Io.ConcurrentError)!u32 {
    var left: Shelf = .{ .boxes = 50 };
    var right: Shelf = .{ .boxes = 50 };

    var group: Io.Group = .init;
    defer group.cancel(io);
    try group.concurrent(io, moveMany, .{ io, &left, &right, times });
    try group.concurrent(io, moveMany, .{ io, &right, &left, times });
    try group.await(io);
    return left.boxes + right.boxes;
}

const Meter = struct {
    permits: Io.Semaphore,
    inside: std.atomic.Value(u32) = .init(0),
    peak: std.atomic.Value(u32) = .init(0),

    fn visit(self: *Meter, io: Io) Io.Cancelable!void {
        try self.permits.wait(io);
        defer self.permits.post(io);

        const now = self.inside.fetchAdd(1, .monotonic) + 1;
        defer _ = self.inside.fetchSub(1, .monotonic);
        _ = self.peak.fetchMax(now, .monotonic);
        try io.sleep(.fromMilliseconds(5), .awake);
    }
};

/// Many tasks, and only some inside at a time. Returns the most seen together.
fn mostInside(
    io: Io,
    visitors: u32,
    permits: u32,
) (Io.Cancelable || Io.ConcurrentError)!u32 {
    var meter: Meter = .{ .permits = .{ .permits = permits } };
    var group: Io.Group = .init;
    defer group.cancel(io);
    for (0..visitors) |_| try group.concurrent(io, Meter.visit, .{ &meter, io });
    try group.await(io);
    return meter.peak.load(.monotonic);
}

test "no box is lost, and nobody gets stuck" {
    try std.testing.expectEqual(100, try moveBothWays(std.testing.io, 2000));
}

test "the queue loses nothing" {
    try std.testing.expectEqual(500_500, try sumThrough(std.testing.io, 1000));
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    std.debug.print("soma: {d}\n", .{try sumThrough(io, 100)});
    std.debug.print("caixas: {d}\n", .{try moveBothWays(io, 2000)});
    std.debug.print("no máximo três juntos: {any}\n", .{try mostInside(io, 12, 3) <= 3});
}
