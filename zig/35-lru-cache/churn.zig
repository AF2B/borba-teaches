//! Two maps where keys come and go. Run it with -O ReleaseFast.
const std = @import("std");

const Io = std.Io;

const capacity = 25_000;
const rounds = 4;

pub fn main(init: std.process.Init) !void {
    std.debug.print("AutoHashMap\n", .{});
    try measure(std.AutoHashMapUnmanaged(u32, u32), init.gpa, init.io);
    std.debug.print("array_hash_map.Auto\n", .{});
    try measure(std.array_hash_map.Auto(u32, u32), init.gpa, init.io);
}

/// Fills a map. Then each round exchanges every key for a new one.
fn measure(comptime Map: type, allocator: std.mem.Allocator, io: Io) !void {
    var map: Map = .empty;
    defer map.deinit(allocator);
    try map.ensureTotalCapacity(allocator, capacity);

    for (0..capacity) |key| map.putAssumeCapacity(@intCast(key), 0);
    var oldest: u32 = 0;
    for (1..rounds + 1) |round| {
        const start = Io.Clock.awake.now(io);
        for (0..capacity) |_| {
            if (!remove(&map, oldest)) return error.KeyLost;
            map.putAssumeCapacity(oldest + capacity, 0);
            oldest += 1;
        }
        const elapsed = start.untilNow(io, .awake);
        std.debug.print("  volta {d}: {d} us\n", .{ round, elapsed.toMicroseconds() });
    }
}

/// The two maps give different names to the same work.
fn remove(map: anytype, key: u32) bool {
    return if (@hasDecl(@TypeOf(map.*), "swapRemove")) map.swapRemove(key) else map.remove(key);
}
