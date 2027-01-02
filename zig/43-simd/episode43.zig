//! SIMD: one instruction, many values.
const std = @import("std");

/// How many bytes fit in one register of the processor we compile for.
const lanes = std.simd.suggestVectorLength(u8) orelse 16;
const Chunk = @Vector(lanes, u8);

/// Where a byte appears for the first time, one byte at a time.
pub fn findOne(text: []const u8, wanted: u8) ?usize {
    for (text, 0..) |byte, index| {
        if (byte == wanted) return index;
    }
    return null;
}

/// The same, many bytes at a time.
pub fn findMany(text: []const u8, wanted: u8) ?usize {
    const pattern: Chunk = @splat(wanted);
    var index: usize = 0;
    while (index + lanes <= text.len) : (index += lanes) {
        const chunk: Chunk = text[index..][0..lanes].*;
        const equal = chunk == pattern;
        if (@reduce(.Or, equal)) return index + std.simd.firstTrue(equal).?;
    }
    // The end is smaller than a register.
    const found = findOne(text[index..], wanted) orelse return null;
    return index + found;
}

/// A plain sum, one number at a time.
pub fn sumPlain(numbers: []const u32) u64 {
    var sum: u64 = 0;
    for (numbers) |number| sum += number;
    return sum;
}

/// The same sum with SIMD written by hand.
pub fn sumByHand(numbers: []const u32) u64 {
    const Sums = @Vector(8, u64);
    var sums: Sums = @splat(0);
    var index: usize = 0;
    while (index + 8 <= numbers.len) : (index += 8) {
        sums += @as(@Vector(8, u32), numbers[index..][0..8].*);
    }
    return @reduce(.Add, sums) + sumPlain(numbers[index..]);
}

/// Limits every sample to a range, without any `if`.
fn limit(samples: @Vector(4, i32), lowest: i32, highest: i32) @Vector(4, i32) {
    const low: @Vector(4, i32) = @splat(lowest);
    const high: @Vector(4, i32) = @splat(highest);
    return @max(low, @min(high, samples));
}

test "the two sums agree" {
    var numbers: [21]u32 = undefined;
    for (&numbers, 0..) |*number, index| {
        number.* = std.math.maxInt(u32) - @as(u32, @intCast(index));
    }
    for (0..numbers.len + 1) |len| {
        try std.testing.expectEqual(sumPlain(numbers[0..len]), sumByHand(numbers[0..len]));
    }
}

test "the fast way agrees with the simple one" {
    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    var text: [3 * lanes + 5]u8 = undefined;
    for (0..20_000) |_| {
        for (&text) |*byte| byte.* = random.uintLessThan(u8, 60);
        const from = random.uintAtMost(usize, text.len);
        const to = random.intRangeAtMost(usize, from, text.len);
        const part = text[from..to];
        const wanted = random.uintLessThan(u8, 60);
        try std.testing.expectEqual(findOne(part, wanted), findMany(part, wanted));
    }
}

pub fn main() void {
    const text = "uma linha bem comprida, para passar de um registrador inteiro\nfim";
    std.debug.print("achou em {?d} e {?d}\n", .{ findOne(text, '\n'), findMany(text, '\n') });
    std.debug.print("limitados: {any}\n", .{limit(.{ -5, 20, 130, 99 }, 0, 100)});
}
