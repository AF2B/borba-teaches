//! The same reader without one check. Can you see which one?
const std = @import("std");

const mark = "NAME";
const longest_name = 20;

fn readName(bytes: []const u8) error{Invalid}![]const u8 {
    const head = mark.len + 1;
    if (bytes.len < head) return error.Invalid;
    if (!std.mem.startsWith(u8, bytes, mark)) return error.Invalid;
    const size = bytes[mark.len];
    if (size > longest_name) return error.Invalid;
    return bytes[head..][0..size];
}

test "a hundred thousand random entries" {
    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    var buffer: [32]u8 = undefined;
    for (0..100_000) |_| {
        const bytes = buffer[0..random.uintAtMost(usize, buffer.len)];
        random.bytes(bytes);
        std.mem.doNotOptimizeAway(readName(bytes));
    }
}

/// An entry that works: its size in four bytes, and then the bytes.
const good_entry = "\x08\x00\x00\x00NAME\x03ana";

fn check(_: void, smith: *std.testing.Smith) anyerror!void {
    var buffer: [32]u8 = undefined;
    const bytes = buffer[0..smith.slice(&buffer)];
    std.mem.doNotOptimizeAway(readName(bytes));
}

test "entries that the fuzzer invents" {
    try std.testing.fuzz({}, check, .{ .corpus = &.{good_entry} });
}
