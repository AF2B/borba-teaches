//! Looking for a byte, and adding numbers. Run it with: zig run -O ReleaseFast bench.zig
const std = @import("std");

const episode = @import("episode43.zig");

const Io = std.Io;

const size = 1 << 20;
const rounds = 501;

pub fn main(init: std.process.Init) !void {
    const text = try init.gpa.alloc(u8, size);
    defer init.gpa.free(text);
    @memset(text, 'a');
    text[size - 1] = '\n';

    std.debug.print("findOne:       {d} us\n", .{shortest(init.io, episode.findOne, text)});
    std.debug.print("findMany:      {d} us\n", .{shortest(init.io, episode.findMany, text)});
    std.debug.print("biblioteca:    {d} us\n", .{shortest(init.io, findStandard, text)});

    const numbers = try init.gpa.alloc(u32, size);
    defer init.gpa.free(numbers);
    @memset(numbers, 7);
    std.debug.print("sumPlain:      {d} us\n", .{shortestSum(init.io, episode.sumPlain, numbers)});
    std.debug.print("sumByHand:     {d} us\n", .{shortestSum(init.io, episode.sumByHand, numbers)});
}

fn shortestSum(io: Io, comptime function: anytype, numbers: []const u32) i64 {
    var best: i64 = std.math.maxInt(i64);
    for (0..rounds) |_| {
        std.mem.doNotOptimizeAway(numbers.ptr);
        const start = Io.Clock.awake.now(io);
        std.mem.doNotOptimizeAway(function(numbers));
        best = @min(best, start.untilNow(io, .awake).toMicroseconds());
    }
    return best;
}

fn findStandard(text: []const u8, wanted: u8) ?usize {
    return std.mem.findScalar(u8, text, wanted);
}

fn shortest(io: Io, comptime function: anytype, text: []const u8) i64 {
    var best: i64 = std.math.maxInt(i64);
    for (0..rounds) |_| {
        // The compiler must not guess what is in the text.
        std.mem.doNotOptimizeAway(text.ptr);
        const start = Io.Clock.awake.now(io);
        std.mem.doNotOptimizeAway(function(text, '\n'));
        best = @min(best, start.untilNow(io, .awake).toMicroseconds());
    }
    return best;
}
