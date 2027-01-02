//! Concurrency: more than one thing in progress at the same time.
const std = @import("std");

const Io = std.Io;

const pause_ms = 200;
const queue_size = 4;

/// Waits a little, like a request to another computer would.
fn slowDouble(io: Io, number: u32) Io.Cancelable!u32 {
    try io.sleep(.fromMilliseconds(pause_ms), .awake);
    return number * 2;
}

/// Starts two waits together and adds the answers.
fn bothDoubled(io: Io) Io.Cancelable!u32 {
    var first = io.async(slowDouble, .{ io, 10 });
    var second = io.async(slowDouble, .{ io, 11 });

    const first_answer = first.await(io);
    const second_answer = second.await(io);
    return try first_answer + try second_answer;
}

fn addMany(counter: *std.atomic.Value(u32), times: u32) void {
    for (0..times) |_| _ = counter.fetchAdd(1, .monotonic);
}

/// Many tasks add to the same number.
fn countTogether(io: Io, tasks: u32, times: u32) Io.Cancelable!u32 {
    var counter: std.atomic.Value(u32) = .init(0);

    var group: Io.Group = .init;
    defer group.cancel(io);
    for (0..tasks) |_| group.async(io, addMany, .{ &counter, times });
    try group.await(io);

    return counter.load(.monotonic);
}

/// The smallest and the largest number seen. Both change together.
const Range = struct {
    mutex: Io.Mutex = .init,
    lowest: u32 = std.math.maxInt(u32),
    highest: u32 = 0,

    fn add(self: *Range, io: Io, number: u32) Io.Cancelable!void {
        try self.mutex.lock(io);
        defer self.mutex.unlock(io);

        self.lowest = @min(self.lowest, number);
        self.highest = @max(self.highest, number);
    }
};

/// Sends numbers and closes the queue in the end.
fn produce(io: Io, queue: *Io.Queue(u32), amount: u32) void {
    defer queue.close(io);

    // Closed or canceled: nobody wants more numbers.
    for (0..amount) |index| queue.putOne(io, @intCast(index + 1)) catch return;
}

/// Adds the numbers that another task sends.
fn sumFromQueue(io: Io, amount: u32) !u32 {
    var places: [queue_size]u32 = undefined;
    var queue: Io.Queue(u32) = .init(&places);

    var producer = try io.concurrent(produce, .{ io, &queue, amount });
    defer producer.cancel(io);

    var sum: u32 = 0;
    while (queue.getOne(io)) |number| {
        sum += number;
    } else |err| switch (err) {
        error.Closed => return sum,
        error.Canceled => |canceled| return canceled,
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const start = Io.Clock.awake.now(io);
    std.debug.print("soma: {d}\n", .{try bothDoubled(io)});
    const elapsed = start.untilNow(io, .awake).toMilliseconds();
    std.debug.print("esperou uma vez só: {any}\n", .{elapsed < 2 * pause_ms});

    std.debug.print("contador: {d}\n", .{try countTogether(io, 4, 1000)});

    var range: Range = .{};
    var group: Io.Group = .init;
    defer group.cancel(io);
    for ([_]u32{ 7, 3, 9 }) |number| group.async(io, Range.add, .{ &range, io, number });
    try group.await(io);
    std.debug.print("de {d} até {d}\n", .{ range.lowest, range.highest });

    std.debug.print("fila: {d}\n", .{try sumFromQueue(io, 100)});
}
