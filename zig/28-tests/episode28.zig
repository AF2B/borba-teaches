//! Tests: programs that check other programs.
const std = @import("std");

const Allocator = std.mem.Allocator;

const runs = 1000;
const seed = 42;
const max_percent = 100;
const max_price = 1_000_000;

const DiscountError = error{PercentTooLarge};

/// The price after a discount. Cents that do not divide stay in the price.
fn discounted(price: u32, percent: u32) DiscountError!u32 {
    if (percent > max_percent) return error.PercentTooLarge;

    const off = @as(u64, price) * percent / max_percent;
    return price - @as(u32, @intCast(off));
}

/// Joins two words with a space. The caller frees the text.
fn joinWords(allocator: Allocator, first: []const u8, second: []const u8) Allocator.Error![]u8 {
    const left = try allocator.dupe(u8, first);
    defer allocator.free(left);

    return std.mem.concat(allocator, u8, &.{ left, " ", second });
}

test "a discount takes its part" {
    try std.testing.expectEqual(900, try discounted(1000, 10));
}

test "nobody gives more than everything" {
    try std.testing.expectError(error.PercentTooLarge, discounted(1000, 101));
}

test "a discounted price never grows" {
    var random_source: std.Random.DefaultPrng = .init(seed);
    const random = random_source.random();

    for (0..runs) |_| {
        const price = random.uintAtMost(u32, max_price);
        const percent = random.uintAtMost(u32, max_percent);
        try std.testing.expect(try discounted(price, percent) <= price);
    }
}

fn checkJoin(allocator: Allocator) !void {
    const text = try joinWords(allocator, "good", "day");
    defer allocator.free(text);
    try std.testing.expectEqualStrings("good day", text);
}

test "words join, even when memory runs out" {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkJoin, .{});
}

pub fn main() !void {
    std.debug.print("with the discount: {d}\n", .{try discounted(1000, 10)});
}
