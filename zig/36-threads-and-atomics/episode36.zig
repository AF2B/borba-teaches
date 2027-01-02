//! Threads and atomics: many cores, one memory.
const std = @import("std");

const Thread = std.Thread;

const workers = 4;

fn sumPart(numbers: []const u32, answer: *u64) void {
    var sum: u64 = 0;
    for (numbers) |number| sum += number;
    answer.* = sum;
}

/// Each thread adds its own part. Nobody writes where another one writes.
fn sumTogether(numbers: []const u32) Thread.SpawnError!u64 {
    var partials: [workers]u64 = @splat(0);
    var threads: [workers]Thread = undefined;
    var started: usize = 0;
    {
        // The end of this block waits, even when a thread could not start.
        defer for (threads[0..started]) |thread| thread.join();

        for (&threads, &partials, 0..) |*thread, *partial, index| {
            const from = numbers.len * index / workers;
            const to = numbers.len * (index + 1) / workers;
            thread.* = try .spawn(.{}, sumPart, .{ numbers[from..to], partial });
            started += 1;
        }
    }

    var total: u64 = 0;
    for (partials) |partial| total += partial;
    return total;
}

const Seats = std.atomic.Value(u32);

/// Takes one seat, if there is any left.
fn takeSeat(seats: *Seats) bool {
    var seen = seats.load(.monotonic);
    while (seen > 0) {
        seen = seats.cmpxchgWeak(
            seen,
            seen - 1,
            .monotonic,
            .monotonic,
        ) orelse return true;
    }
    return false;
}

fn sell(seats: *Seats, sold: *Seats, attempts: u32) void {
    for (0..attempts) |_| {
        if (takeSeat(seats)) _ = sold.fetchAdd(1, .monotonic);
    }
}

/// Two sellers compete for the same seats. Returns how many were sold.
fn sellFromTwoPlaces(available: u32) Thread.SpawnError!u32 {
    var seats: Seats = .init(available);
    var sold: Seats = .init(0);

    const other = try Thread.spawn(.{}, sell, .{ &seats, &sold, available });
    sell(&seats, &sold, available);
    other.join();
    return sold.load(.monotonic);
}

/// A letter that one thread writes and another one reads.
const Mailbox = struct {
    letter: u32 = 0,
    ready: std.atomic.Value(bool) = .init(false),

    fn deliver(self: *Mailbox, letter: u32) void {
        self.letter = letter;
        self.ready.store(true, .release);
    }

    fn collect(self: *Mailbox) u32 {
        while (!self.ready.load(.acquire)) std.atomic.spinLoopHint();
        return self.letter;
    }
};

test "no seat is sold twice" {
    for (0..50) |_| {
        try std.testing.expectEqual(1000, try sellFromTwoPlaces(1000));
    }
}

pub fn main(init: std.process.Init) !void {
    const numbers = try init.gpa.alloc(u32, 1_000_000);
    defer init.gpa.free(numbers);
    for (numbers, 1..) |*number, index| number.* = @intCast(index);
    std.debug.print("soma: {d}\n", .{try sumTogether(numbers)});

    std.debug.print("vendidos: {d}\n", .{try sellFromTwoPlaces(1000)});

    var mailbox: Mailbox = .{};
    const writer = try Thread.spawn(.{}, Mailbox.deliver, .{ &mailbox, 42 });
    std.debug.print("carta: {d}\n", .{mailbox.collect()});
    writer.join();
}
