//! Hash table: how a key becomes a place.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// The largest part of the places that may be in use, in quarters.
const max_quarters = 3;

/// A map from number to number. The function says where each key should be.
fn Table(comptime hash: fn (key: u32) u64) type {
    return struct {
        const Self = @This();
        const Entry = struct { key: u32, value: u32 };

        places: []?Entry,
        len: usize = 0,

        fn init(allocator: Allocator, capacity: usize) Allocator.Error!Self {
            const places = try allocator.alloc(?Entry, capacity);
            @memset(places, null);
            return .{ .places = places };
        }

        fn deinit(self: *Self, allocator: Allocator) void {
            allocator.free(self.places);
            self.* = undefined;
        }

        /// The place a key has when nobody is in the way.
        fn home(self: Self, key: u32) usize {
            return @intCast(hash(key) % self.places.len);
        }

        fn after(self: Self, place: usize) usize {
            return (place + 1) % self.places.len;
        }

        /// How many places there are from one to the other, going forward.
        fn distance(self: Self, from: usize, to: usize) usize {
            return (to + self.places.len - from) % self.places.len;
        }

        /// Where a key is, or the empty place where it would go.
        fn find(self: Self, key: u32) usize {
            var place = self.home(key);
            while (self.places[place]) |entry| : (place = self.after(place)) {
                if (entry.key == key) break;
            }
            return place;
        }

        fn get(self: Self, key: u32) ?u32 {
            const entry = self.places[self.find(key)] orelse return null;
            return entry.value;
        }

        fn put(
            self: *Self,
            allocator: Allocator,
            key: u32,
            value: u32,
        ) Allocator.Error!void {
            if (self.places[self.find(key)] == null) {
                const full = (self.len + 1) * 4 > self.places.len * max_quarters;
                if (full) try self.grow(allocator);
                self.len += 1;
            }
            self.places[self.find(key)] = .{ .key = key, .value = value };
        }

        /// Every key changes place, because the place depends on the capacity.
        fn grow(self: *Self, allocator: Allocator) Allocator.Error!void {
            var larger: Self = try .init(allocator, self.places.len * 2);
            for (self.places) |place| {
                const entry = place orelse continue;
                larger.places[larger.find(entry.key)] = entry;
            }
            larger.len = self.len;
            allocator.free(self.places);
            self.* = larger;
        }

        /// Takes a key out and pulls back the ones that it pushed forward.
        fn remove(self: *Self, key: u32) bool {
            var hole = self.find(key);
            if (self.places[hole] == null) return false;
            self.places[hole] = null;
            self.len -= 1;

            var place = self.after(hole);
            while (self.places[place]) |entry| : (place = self.after(place)) {
                const walked = self.distance(self.home(entry.key), place);
                if (walked < self.distance(hole, place)) continue;
                self.places[hole] = entry;
                self.places[place] = null;
                hole = place;
            }
            return true;
        }

        /// The most places that a search looks at to find some key.
        fn longestSearch(self: Self) usize {
            var longest: usize = 0;
            for (self.places, 0..) |place, index| {
                const entry = place orelse continue;
                longest = @max(longest, self.distance(self.home(entry.key), index) + 1);
            }
            return longest;
        }
    };
}

/// The key as it came. Easy to follow, and a bad choice.
fn itself(key: u32) u64 {
    return key;
}

/// Mixes the bits, so that similar keys go to distant places.
fn mixed(key: u32) u64 {
    return std.hash.Wyhash.hash(0, std.mem.asBytes(&key));
}

/// The longest search after putting 1000 keys that are `step` apart.
fn longestWith(
    comptime hash: fn (key: u32) u64,
    allocator: Allocator,
    step: u32,
) Allocator.Error!usize {
    var table: Table(hash) = try .init(allocator, 8);
    defer table.deinit(allocator);
    for (0..1000) |index| {
        try table.put(allocator, @as(u32, @intCast(index)) * step, 0);
    }
    return table.longestSearch();
}

test "it answers like the map of the library" {
    const gpa = std.testing.allocator;
    var table: Table(itself) = try .init(gpa, 8);
    defer table.deinit(gpa);
    var model: std.AutoHashMapUnmanaged(u32, u32) = .empty;
    defer model.deinit(gpa);

    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    for (0..10_000) |_| {
        const key = random.uintLessThan(u32, 64);
        if (random.boolean()) {
            const value = random.int(u32);
            try table.put(gpa, key, value);
            try model.put(gpa, key, value);
        } else {
            try std.testing.expectEqual(model.remove(key), table.remove(key));
        }
        const asked = random.uintLessThan(u32, 64);
        try std.testing.expectEqual(model.get(asked), table.get(asked));
        try std.testing.expectEqual(model.count(), table.len);
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var ages: Table(itself) = try .init(gpa, 8);
    defer ages.deinit(gpa);
    try ages.put(gpa, 10, 31);
    try ages.put(gpa, 18, 45);
    std.debug.print("casa de 18: {d}, ficou em {d}\n", .{ ages.home(18), ages.find(18) });
    std.debug.print("idade: {?d}\n", .{ages.get(18)});

    _ = ages.remove(10);
    std.debug.print("depois de tirar 10: {d}\n", .{ages.find(18)});

    std.debug.print("busca mais longa: {d} e {d}\n", .{
        try longestWith(itself, gpa, 2048),
        try longestWith(mixed, gpa, 2048),
    });
}
