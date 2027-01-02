//! Hash maps: find a value by its key, without looking at all of them.
const std = @import("std");

const Allocator = std.mem.Allocator;

const Counts = std.StringHashMapUnmanaged(u32);

const plurals: std.StaticStringMap([]const u8) = .initComptime(.{
    .{ "pão", "pães" },
    .{ "mão", "mãos" },
});

/// How many times each word appears. The keys point into the text.
/// The caller calls deinit.
fn countWords(allocator: Allocator, text: []const u8) Allocator.Error!Counts {
    var counts: Counts = .empty;
    errdefer counts.deinit(allocator);

    var words = std.mem.tokenizeScalar(u8, text, ' ');
    while (words.next()) |word| {
        const entry = try counts.getOrPut(allocator, word);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }
    return counts;
}

/// Whether some number appears twice.
fn hasRepeated(allocator: Allocator, numbers: []const u32) Allocator.Error!bool {
    var seen: std.AutoHashMapUnmanaged(u32, void) = .empty;
    defer seen.deinit(allocator);

    for (numbers) |number| {
        if (seen.contains(number)) return true;
        try seen.put(allocator, number, {});
    }
    return false;
}

/// The plural of a word that does not follow the rule.
fn pluralOf(word: []const u8) ?[]const u8 {
    return plurals.get(word);
}

/// Shows words and numbers in the order in which they came.
fn showInOrder(allocator: Allocator) Allocator.Error!void {
    var prices: std.array_hash_map.String(u32) = .empty;
    defer prices.deinit(allocator);
    try prices.put(allocator, "pão", 2);
    try prices.put(allocator, "café", 12);
    try prices.put(allocator, "leite", 6);

    for (prices.keys(), prices.values()) |name, price| {
        std.debug.print("{s}: {d}\n", .{ name, price });
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var counts = try countWords(gpa, "sol mar sol lua sol");
    defer counts.deinit(gpa);
    std.debug.print("sol: {d}\n", .{counts.get("sol").?});
    std.debug.print("rio: {any}\n", .{counts.get("rio")});
    std.debug.print("palavras: {d}\n", .{counts.count()});

    std.debug.print("repete: {any}\n", .{try hasRepeated(gpa, &.{ 1, 2, 1 })});
    std.debug.print("plural: {s}\n", .{pluralOf("pão") orelse "?"});
    try showInOrder(gpa);
}
