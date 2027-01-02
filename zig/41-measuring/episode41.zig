//! Measuring: how to compare two ways without fooling yourself.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// Times of many runs, from the shortest to the longest.
pub const Samples = struct {
    sorted: []const u64,

    /// Puts the times in order, in the same place.
    pub fn of(times: []u64) Samples {
        std.debug.assert(times.len > 0);
        std.mem.sort(u64, times, {}, std.sort.asc(u64));
        return .{ .sorted = times };
    }

    /// The time that this part of the runs does not pass.
    pub fn percentile(self: Samples, percent: u7) u64 {
        std.debug.assert(percent >= 1 and percent <= 100);
        const rank = (self.sorted.len * percent + 99) / 100;
        return self.sorted[rank - 1];
    }

    pub fn mean(self: Samples) u64 {
        var sum: u64 = 0;
        for (self.sorted) |time| sum += time;
        return sum / self.sorted.len;
    }
};

/// Compares every number with all that come after it. Asks for no memory.
pub fn repeatsByPairs(numbers: []const u32) bool {
    for (numbers, 1..) |number, next| {
        for (numbers[next..]) |other| {
            if (number == other) return true;
        }
    }
    return false;
}

/// Keeps the ones it saw in a map. Looks at each number only once.
pub fn repeatsByMap(allocator: Allocator, numbers: []const u32) Allocator.Error!bool {
    var seen: std.AutoHashMapUnmanaged(u32, void) = .empty;
    defer seen.deinit(allocator);
    try seen.ensureTotalCapacity(allocator, @intCast(numbers.len));

    for (numbers) |number| {
        const entry = seen.getOrPutAssumeCapacity(number);
        if (entry.found_existing) return true;
    }
    return false;
}

/// How many comparisons the first way makes when nothing repeats.
fn pairs(amount: u64) u64 {
    return amount * (amount - 1) / 2;
}

test "both ways agree" {
    const gpa = std.testing.allocator;
    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    for (0..500) |round| {
        var numbers: [20]u32 = undefined;
        for (&numbers) |*number| number.* = random.uintLessThan(u32, 200);
        const some = numbers[0 .. round % (numbers.len + 1)];
        try std.testing.expectEqual(repeatsByPairs(some), try repeatsByMap(gpa, some));
    }
}

pub fn main(init: std.process.Init) !void {
    var times = [_]u64{ 12, 11, 12, 95, 13, 11, 12, 12, 11, 12 };
    const samples: Samples = .of(&times);
    std.debug.print("average {d}, median {d}, worst {d}\n", .{
        samples.mean(),
        samples.percentile(50),
        samples.percentile(100),
    });

    const numbers = [_]u32{ 7, 3, 9, 3 };
    std.debug.print("repeats: {any} and {any}\n", .{
        repeatsByPairs(&numbers),
        try repeatsByMap(init.gpa, &numbers),
    });
}
