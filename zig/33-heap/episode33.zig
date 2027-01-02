//! Heap: the smallest one is always on top.
const std = @import("std");

const Allocator = std.mem.Allocator;
const Order = std.math.Order;

/// Numbers that leave from the smallest to the largest.
const Heap = struct {
    items: std.ArrayList(u32),

    const empty: Heap = .{ .items = .empty };

    fn deinit(self: *Heap, allocator: Allocator) void {
        self.items.deinit(allocator);
        self.* = undefined;
    }

    /// Puts a number in the end and lets it rise.
    fn push(self: *Heap, allocator: Allocator, number: u32) Allocator.Error!void {
        try self.items.append(allocator, number);
        self.rise(self.items.items.len - 1);
    }

    /// Takes the smallest. The last one goes to the top and sinks.
    fn pop(self: *Heap) ?u32 {
        if (self.items.items.len == 0) return null;
        const smallest = self.items.swapRemove(0);
        self.sink(0);
        return smallest;
    }

    /// Exchanges an item with its parent while the parent is larger.
    fn rise(self: *Heap, start: usize) void {
        const items = self.items.items;
        var child = start;
        while (child > 0) {
            const parent = (child - 1) / 2;
            if (items[parent] <= items[child]) break;
            std.mem.swap(u32, &items[parent], &items[child]);
            child = parent;
        }
    }

    /// Exchanges an item with its smaller child while that child is smaller.
    fn sink(self: *Heap, start: usize) void {
        const items = self.items.items;
        var parent = start;
        while (parent * 2 + 1 < items.len) {
            var child = parent * 2 + 1;
            if (child + 1 < items.len and items[child + 1] < items[child]) child += 1;
            if (items[parent] <= items[child]) break;
            std.mem.swap(u32, &items[parent], &items[child]);
            parent = child;
        }
    }
};

/// The largest numbers, in no order, with memory for only `amount` of them.
/// The caller frees it.
fn largest(
    allocator: Allocator,
    numbers: []const u32,
    amount: usize,
) Allocator.Error![]u32 {
    var chosen: Heap = .empty;
    errdefer chosen.deinit(allocator);

    for (numbers) |number| {
        try chosen.push(allocator, number);
        if (chosen.items.items.len > amount) _ = chosen.pop();
    }
    return chosen.items.toOwnedSlice(allocator);
}

const Task = struct {
    due: u32,
    arrival: u32,
    name: []const u8,

    /// The earliest due first. In a tie, the one that arrived first.
    fn compare(_: void, one: Task, other: Task) Order {
        return std.math.order(one.due, other.due)
            .differ() orelse std.math.order(one.arrival, other.arrival);
    }
};

const Agenda = std.PriorityQueue(Task, void, Task.compare);

fn showAgenda(allocator: Allocator, writer: *std.Io.Writer) !void {
    var agenda: Agenda = .empty;
    defer agenda.deinit(allocator);
    try agenda.push(allocator, .{ .due = 9, .arrival = 0, .name = "water" });
    try agenda.push(allocator, .{ .due = 3, .arrival = 1, .name = "bake" });
    try agenda.push(allocator, .{ .due = 9, .arrival = 2, .name = "read" });
    try agenda.push(allocator, .{ .due = 1, .arrival = 3, .name = "leave" });

    while (agenda.pop()) |task| {
        try writer.print("{d}h {s}\n", .{ task.due, task.name });
    }
}

test "numbers leave in order, whatever the order they came in" {
    const gpa = std.testing.allocator;
    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();

    for (0..200) |amount| {
        const numbers = try gpa.alloc(u32, amount);
        defer gpa.free(numbers);
        for (numbers) |*number| number.* = random.uintLessThan(u32, 50);

        var heap: Heap = .empty;
        defer heap.deinit(gpa);
        for (numbers) |number| try heap.push(gpa, number);

        std.mem.sort(u32, numbers, {}, std.sort.asc(u32));
        for (numbers) |number| try std.testing.expectEqual(number, heap.pop());
        try std.testing.expectEqual(null, heap.pop());
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var heap: Heap = .empty;
    defer heap.deinit(gpa);
    for ([_]u32{ 7, 3, 9, 1 }) |number| try heap.push(gpa, number);
    std.debug.print("inside: {any}\n", .{heap.items.items});
    while (heap.pop()) |number| std.debug.print("out came {d}\n", .{number});

    const best = try largest(gpa, &.{ 40, 8, 99, 15, 73, 2 }, 2);
    defer gpa.free(best);
    std.debug.print("largest: {any}\n", .{best});

    var buffer: [256]u8 = undefined;
    var out = std.Io.File.stdout().writer(init.io, &buffer);
    try showAgenda(gpa, &out.interface);
    try out.interface.flush();
}
