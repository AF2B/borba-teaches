//! LRU cache: a map and a linked list that work together.
const std = @import("std");

const Allocator = std.mem.Allocator;
const DoublyLinkedList = std.DoublyLinkedList;

/// Remembers the latest answers. When it is full, the one that nobody asks for
/// the longest leaves.
const Cache = struct {
    entries: []Entry,
    used: usize,
    by_key: Places,
    recent: DoublyLinkedList,

    /// The places of the other map get slower with each key that leaves. Here one
    /// leaves at almost every `put`.
    const Places = std.array_hash_map.Auto(u32, *Entry);

    const Entry = struct {
        node: DoublyLinkedList.Node,
        key: u32,
        value: u32,
    };

    /// Asks for all the memory now, and never again.
    fn init(allocator: Allocator, capacity: u32) Allocator.Error!Cache {
        std.debug.assert(capacity > 0);
        const entries = try allocator.alloc(Entry, capacity);
        errdefer allocator.free(entries);

        var by_key: Places = .empty;
        try by_key.ensureTotalCapacity(allocator, capacity);
        return .{ .entries = entries, .used = 0, .by_key = by_key, .recent = .{} };
    }

    fn deinit(self: *Cache, allocator: Allocator) void {
        self.by_key.deinit(allocator);
        allocator.free(self.entries);
        self.* = undefined;
    }

    fn get(self: *Cache, key: u32) ?u32 {
        const entry = self.by_key.get(key) orelse return null;
        self.touch(entry);
        return entry.value;
    }

    fn put(self: *Cache, key: u32, value: u32) void {
        if (self.by_key.get(key)) |entry| {
            entry.value = value;
            self.touch(entry);
            return;
        }
        const entry = self.vacant();
        entry.* = .{ .node = .{}, .key = key, .value = value };
        self.recent.prepend(&entry.node);
        self.by_key.putAssumeCapacity(key, entry);
    }

    /// Moves an entry to the front of the list.
    fn touch(self: *Cache, entry: *Entry) void {
        self.recent.remove(&entry.node);
        self.recent.prepend(&entry.node);
    }

    /// An entry that was never used, or the one that is out of fashion.
    fn vacant(self: *Cache) *Entry {
        if (self.used < self.entries.len) {
            defer self.used += 1;
            return &self.entries[self.used];
        }
        const entry = entryOf(self.recent.pop().?);
        _ = self.by_key.swapRemove(entry.key);
        return entry;
    }

    /// From the address of a field to the address of the struct around it.
    fn entryOf(node: *DoublyLinkedList.Node) *Entry {
        return @alignCast(@fieldParentPtr("node", node));
    }

    /// Writes the keys, from the latest to the oldest.
    fn keys(self: *const Cache, found: []u32) []u32 {
        var len: usize = 0;
        var next = self.recent.first;
        while (next) |node| : (next = node.next) {
            found[len] = entryOf(node).key;
            len += 1;
        }
        return found[0..len];
    }
};

/// A simple and slow cache, to compare: a list from the oldest to the latest.
const Model = struct {
    const Pair = struct { key: u32, value: u32 };

    pairs: std.ArrayList(Pair),
    capacity: usize,

    fn get(self: *Model, key: u32) ?u32 {
        for (self.pairs.items, 0..) |pair, index| {
            if (pair.key != key) continue;
            self.pairs.appendAssumeCapacity(self.pairs.orderedRemove(index));
            return pair.value;
        }
        return null;
    }

    fn put(self: *Model, key: u32, value: u32) void {
        if (self.get(key) != null) {
            self.pairs.items[self.pairs.items.len - 1].value = value;
            return;
        }
        if (self.pairs.items.len == self.capacity) _ = self.pairs.orderedRemove(0);
        self.pairs.appendAssumeCapacity(.{ .key = key, .value = value });
    }
};

test "it answers like the simple cache" {
    const gpa = std.testing.allocator;
    const capacity = 8;
    var cache: Cache = try .init(gpa, capacity);
    defer cache.deinit(gpa);
    var model: Model = .{
        .pairs = try .initCapacity(gpa, capacity),
        .capacity = capacity,
    };
    defer model.pairs.deinit(gpa);

    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    for (0..10_000) |_| {
        const key = random.uintLessThan(u32, 2 * capacity);
        if (random.boolean()) {
            const value = random.int(u32);
            cache.put(key, value);
            model.put(key, value);
        } else {
            try std.testing.expectEqual(model.get(key), cache.get(key));
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var cache: Cache = try .init(gpa, 3);
    defer cache.deinit(gpa);
    cache.put(7, 70);
    cache.put(3, 30);
    cache.put(9, 90);

    var found: [3]u32 = undefined;
    std.debug.print("from newest to oldest: {any}\n", .{cache.keys(&found)});

    _ = cache.get(7);
    cache.put(5, 50);
    std.debug.print("after reading 7 and adding 5: {any}\n", .{cache.keys(&found)});
    std.debug.print("is 3 still there? {?d}\n", .{cache.get(3)});
}
