//! How long the two ways take. Run it with: zig run -O ReleaseFast bench.zig
const std = @import("std");

const episode = @import("episode41.zig");

const Io = std.Io;

const rounds = 101;

pub fn main(init: std.process.Init) !void {
    var source: std.Random.DefaultPrng = .init(42);
    std.debug.print("{s:>8} {s:>12} {s:>12}\n", .{ "itens", "pares", "mapa" });
    for ([_]u32{ 8, 32, 128, 1024, 8192 }) |amount| {
        const numbers = try init.gpa.alloc(u32, amount);
        defer init.gpa.free(numbers);
        for (numbers, 0..) |*number, index| number.* = @intCast(index);
        source.random().shuffle(u32, numbers);

        const calls = @max(1, 8192 / amount);
        const by_pairs = try measure(init.io, calls, byPairs, numbers);
        const by_map = try measure(init.io, calls, byMap, numbers);
        std.debug.print("{d:>8} {d:>9} ns {d:>9} ns\n", .{ amount, by_pairs, by_map });
    }
}

fn byPairs(numbers: []const u32) !bool {
    return episode.repeatsByPairs(numbers);
}

fn byMap(numbers: []const u32) !bool {
    return episode.repeatsByMap(std.heap.smp_allocator, numbers);
}

/// The median time of one call. Short calls are timed in groups, because looking
/// at the clock also takes time.
fn measure(
    io: Io,
    calls: u32,
    comptime function: fn (numbers: []const u32) anyerror!bool,
    numbers: []const u32,
) !u64 {
    var times: [rounds]u64 = undefined;
    for (&times) |*time| {
        const start = Io.Clock.awake.now(io);
        for (0..calls) |_| std.mem.doNotOptimizeAway(try function(numbers));
        time.* = @intCast(@divTrunc(start.untilNow(io, .awake).toNanoseconds(), calls));
    }
    return episode.Samples.of(&times).percentile(50);
}
