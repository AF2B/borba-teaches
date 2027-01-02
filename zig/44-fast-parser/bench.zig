//! The four versions, on ten million lines.
//! Run it with: zig run -O ReleaseFast bench.zig
const std = @import("std");

const episode = @import("episode44.zig");

const Io = std.Io;

const line_amount = 10_000_000;
const rounds = 5;

pub fn main(init: std.process.Init) !void {
    const allocator = std.heap.smp_allocator;
    const text = try episode.inventText(allocator, line_amount);
    defer allocator.free(text);
    std.debug.print("{d} MB\n", .{text.len / 1_000_000});

    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    const only = if (arguments.len > 1) arguments[1] else "";
    inline for (.{ "simple", "digits", "steady", "together" }, 0..) |name, version| {
        if (only.len == 0 or std.mem.eql(u8, only, name)) {
            var best: i64 = std.math.maxInt(i64);
            for (0..rounds) |_| {
                const start = Io.Clock.awake.now(init.io);
                var report = try read(version, allocator, init.io, text);
                best = @min(best, start.untilNow(init.io, .awake).toMilliseconds());
                report.deinit(allocator);
            }
            std.debug.print("{s}: {d} ms\n", .{ name, best });
        }
    }
}

fn read(
    version: usize,
    allocator: std.mem.Allocator,
    io: Io,
    text: []const u8,
) !episode.Report {
    return switch (version) {
        0 => episode.readSimple(allocator, text),
        1 => episode.readDigits(allocator, text),
        2 => episode.readSteady(allocator, text),
        else => episode.readTogether(allocator, io, text),
    };
}
