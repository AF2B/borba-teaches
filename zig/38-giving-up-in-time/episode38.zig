//! Giving up in time: cancelation, deadlines and retries.
const std = @import("std");

const Io = std.Io;

/// Answers after some time, as another computer would.
fn slowAnswer(io: Io, answer: u32, delay_ms: i64) Io.Cancelable!u32 {
    try io.sleep(.fromMilliseconds(delay_ms), .awake);
    return answer;
}

const Race = union(enum) {
    answer: Io.Cancelable!u32,
    late: Io.Cancelable!void,
};

const AskError = Io.Cancelable || Io.ConcurrentError || Io.Timeout.Error;

/// The answer, or an error when it takes longer than the limit.
fn askWithin(io: Io, delay_ms: i64, limit_ms: i64) AskError!u32 {
    var places: [2]Race = undefined;
    var race: Io.Select(Race) = .init(io, &places);
    defer race.cancelDiscard();

    try race.concurrent(.answer, slowAnswer, .{ io, 42, delay_ms });
    try race.concurrent(.late, Io.sleep, .{ io, .fromMilliseconds(limit_ms), .awake });

    switch (try race.await()) {
        .answer => |answer| return answer,
        .late => |slept| {
            try slept;
            return error.Timeout;
        },
    }
}

/// Counts what is open, to show that a canceled task cleans up.
const Door = struct {
    open: std.atomic.Value(u32) = .init(0),
    arrived: Io.Event = .unset,

    fn useForLong(self: *Door, io: Io) Io.Cancelable!void {
        _ = self.open.fetchAdd(1, .monotonic);
        defer _ = self.open.fetchSub(1, .monotonic);
        self.arrived.set(io);
        try io.sleep(.fromSeconds(60), .awake);
    }
};

/// Cancels a task in the middle. Returns how many doors were open before and after.
fn cancelHalfway(io: Io) (Io.Cancelable || Io.ConcurrentError)![2]u32 {
    var door: Door = .{};
    var task = try io.concurrent(Door.useForLong, .{ &door, io });
    try door.arrived.wait(io);
    const before = door.open.load(.monotonic);

    task.cancel(io) catch |err| switch (err) {
        error.Canceled => {}, // It was the request.
    };
    return .{ before, door.open.load(.monotonic) };
}

/// A long calculation that looks, from time to time, if it must stop.
fn countForever(io: Io) Io.Cancelable!noreturn {
    const turns_between_looks = 1 << 16;
    var turns: u64 = 0;
    while (true) : (turns +%= 1) {
        if (turns % turns_between_looks == 0) try io.checkCancel();
    }
}

const first_wait_ms = 100;
const longest_wait_ms = 2000;

/// How long to wait before trying again: it doubles each time, up to a limit.
fn ceilingFor(attempt: u5) u32 {
    return @min(longest_wait_ms, @as(u32, first_wait_ms) <<| attempt);
}

/// A random wait under the ceiling, so that clients do not come back together.
fn waitFor(random: std.Random, attempt: u5) u32 {
    return random.uintAtMost(u32, ceilingFor(attempt));
}

/// A service that fails some times before it works.
const Unstable = struct {
    failures: u32,

    fn ask(self: *Unstable) error{Busy}!u32 {
        if (self.failures == 0) return 42;
        self.failures -= 1;
        return error.Busy;
    }
};

/// Asks again while it is busy, `attempts` times at most.
fn askPatiently(
    service: *Unstable,
    io: Io,
    random: std.Random,
    attempts: u5,
) (error{Busy} || Io.Cancelable)!u32 {
    std.debug.assert(attempts > 0);
    for (0..attempts - 1) |attempt| {
        return service.ask() catch {
            const wait_us: i64 = waitFor(random, @intCast(attempt));
            try io.sleep(.fromMicroseconds(wait_us), .awake);
            continue;
        };
    }
    return service.ask();
}

test "the wait grows and never passes the limit" {
    var source: std.Random.DefaultPrng = .init(42);
    var previous: u32 = 0;
    for (0..32) |attempt| {
        const ceiling = ceilingFor(@intCast(attempt));
        try std.testing.expect(ceiling <= longest_wait_ms);
        try std.testing.expect(ceiling >= previous);
        previous = ceiling;
        try std.testing.expect(waitFor(source.random(), @intCast(attempt)) <= ceiling);
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    std.debug.print("fast: {any}\n", .{askWithin(io, 1, 5000)});
    std.debug.print("slow: {any}\n", .{askWithin(io, 60_000, 20)});
    std.debug.print("doors: {any}\n", .{try cancelHalfway(io)});

    var task = try io.concurrent(countForever, .{io});
    std.debug.print("calculation: {any}\n", .{task.cancel(io)});

    for (0..6) |attempt| std.debug.print("{d} ", .{ceilingFor(@intCast(attempt))});
    std.debug.print("ms\n", .{});
}
