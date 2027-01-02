//! Binary search tree: everything in order, and quick to find.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// Numbers without repetition, always in order.
const Tree = struct {
    root: ?*Node = null,

    const Node = struct {
        key: u32,
        left: ?*Node = null,
        right: ?*Node = null,
    };

    fn deinit(self: *Tree, allocator: Allocator) void {
        destroyAll(self.root, allocator);
        self.* = undefined;
    }

    /// The link that leads to a key, or the empty link where it would go.
    fn link(self: *Tree, key: u32) *?*Node {
        var place = &self.root;
        while (place.*) |node| {
            place = switch (std.math.order(key, node.key)) {
                .lt => &node.left,
                .gt => &node.right,
                .eq => break,
            };
        }
        return place;
    }

    fn contains(self: *Tree, key: u32) bool {
        return self.link(key).* != null;
    }

    fn insert(self: *Tree, allocator: Allocator, key: u32) Allocator.Error!void {
        const place = self.link(key);
        if (place.* != null) return;
        const node = try allocator.create(Node);
        node.* = .{ .key = key };
        place.* = node;
    }

    fn remove(self: *Tree, allocator: Allocator, key: u32) bool {
        const place = self.link(key);
        const node = place.* orelse return false;
        defer allocator.destroy(node);

        if (node.left == null) {
            place.* = node.right;
        } else if (node.right == null) {
            place.* = node.left;
        } else {
            const heir = takeSmallest(&node.right);
            heir.left = node.left;
            heir.right = node.right;
            place.* = heir;
        }
        return true;
    }

    /// Takes the leftmost node out. The link must not be empty.
    fn takeSmallest(start: *?*Node) *Node {
        var place = start;
        while (place.*.?.left != null) place = &place.*.?.left;
        const node = place.*.?;
        place.* = node.right;
        return node;
    }
};

fn destroyAll(start: ?*Tree.Node, allocator: Allocator) void {
    const node = start orelse return;
    destroyAll(node.left, allocator);
    destroyAll(node.right, allocator);
    allocator.destroy(node);
}

/// Adds to a list the keys from one number to another, in order.
fn collect(
    start: ?*const Tree.Node,
    allocator: Allocator,
    range: struct { from: u32, to: u32 },
    found: *std.ArrayList(u32),
) Allocator.Error!void {
    const node = start orelse return;
    if (range.from < node.key) try collect(node.left, allocator, range, found);
    if (range.from <= node.key and node.key <= range.to) {
        try found.append(allocator, node.key);
    }
    if (node.key < range.to) try collect(node.right, allocator, range, found);
}

/// How many floors a tree has.
fn height(start: ?*const Tree.Node) usize {
    const node = start orelse return 0;
    return 1 + @max(height(node.left), height(node.right));
}

const amount = 1000;

/// The height of a tree with 1000 numbers that enter in some order.
fn heightWith(
    allocator: Allocator,
    order: enum { ascending, shuffled },
) Allocator.Error!usize {
    var numbers: [amount]u32 = undefined;
    for (&numbers, 0..) |*number, index| number.* = @intCast(index);
    if (order == .shuffled) {
        var source: std.Random.DefaultPrng = .init(42);
        source.random().shuffle(u32, &numbers);
    }

    var tree: Tree = .{};
    defer tree.deinit(allocator);
    for (numbers) |number| try tree.insert(allocator, number);
    return height(tree.root);
}

const Balanced = std.Treap(u32, std.math.order);

fn balancedHeight(start: ?*const Balanced.Node) usize {
    const node = start orelse return 0;
    return 1 + @max(balancedHeight(node.children[0]), balancedHeight(node.children[1]));
}

/// The height of a tree that balances itself, with 1000 numbers in order.
fn heightOfBalanced() usize {
    var nodes: [amount]Balanced.Node = undefined;
    var tree: Balanced = .{};
    for (&nodes, 0..) |*node, key| {
        var entry = tree.getEntryFor(@intCast(key));
        entry.set(node);
    }
    return balancedHeight(tree.root);
}

/// The index of a number in a list that is already in order.
fn findSorted(numbers: []const u32, wanted: u32) ?usize {
    return std.sort.binarySearch(u32, numbers, wanted, compareNumbers);
}

fn compareNumbers(wanted: u32, number: u32) std.math.Order {
    return std.math.order(wanted, number);
}

test "it agrees with a list of yes and no" {
    const gpa = std.testing.allocator;
    var tree: Tree = .{};
    defer tree.deinit(gpa);
    var model: [64]bool = @splat(false);

    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    for (0..10_000) |_| {
        const key = random.uintLessThan(u32, model.len);
        if (random.boolean()) {
            try tree.insert(gpa, key);
            model[key] = true;
        } else {
            try std.testing.expectEqual(model[key], tree.remove(gpa, key));
            model[key] = false;
        }
    }

    var found: std.ArrayList(u32) = .empty;
    defer found.deinit(gpa);
    try collect(tree.root, gpa, .{ .from = 0, .to = model.len }, &found);

    var expected: std.ArrayList(u32) = .empty;
    defer expected.deinit(gpa);
    for (model, 0..) |present, key| {
        if (present) try expected.append(gpa, @intCast(key));
    }
    try std.testing.expectEqualSlices(u32, expected.items, found.items);
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var tree: Tree = .{};
    defer tree.deinit(gpa);
    for ([_]u32{ 50, 30, 70, 20, 40, 60 }) |key| try tree.insert(gpa, key);
    std.debug.print("has 40: {any}, has 45: {any}\n", .{ tree.contains(40), tree.contains(45) });

    _ = tree.remove(gpa, 50);
    var found: std.ArrayList(u32) = .empty;
    defer found.deinit(gpa);
    try collect(tree.root, gpa, .{ .from = 25, .to = 65 }, &found);
    std.debug.print("from 25 to 65: {any}\n", .{found.items});

    std.debug.print("levels: {d} and {d}\n", .{
        try heightWith(gpa, .shuffled),
        try heightWith(gpa, .ascending),
    });
}
