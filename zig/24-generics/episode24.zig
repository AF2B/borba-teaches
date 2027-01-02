//! Generics: functions that receive types and functions that build types.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// The larger of two values of any type of number.
fn larger(comptime T: type, a: T, b: T) T {
    return if (a > b) a else b;
}

/// A last-in, first-out pile of items of one type.
fn Stack(comptime T: type) type {
    return struct {
        items: std.ArrayList(T) = .empty,

        const Self = @This();

        fn deinit(self: *Self, allocator: Allocator) void {
            self.items.deinit(allocator);
        }

        fn push(self: *Self, allocator: Allocator, item: T) Allocator.Error!void {
            try self.items.append(allocator, item);
        }

        fn pop(self: *Self) ?T {
            return self.items.pop();
        }
    };
}

/// Two values that travel together.
fn Pair(comptime A: type, comptime B: type) type {
    return struct { first: A, second: B };
}

/// Two times a number, with the same type that came in.
fn double(number: anytype) @TypeOf(number) {
    return number + number;
}

/// Whether a type is a whole number of some size.
fn isInteger(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .int, .comptime_int => true,
        else => false,
    };
}

/// The sum of a list. It explains a wrong type with a clear message.
fn sum(comptime T: type, numbers: []const T) T {
    if (comptime !isInteger(T)) @compileError("sum wants integers, not " ++ @typeName(T));

    var total: T = 0;
    for (numbers) |number| total += number;
    return total;
}

const Settings = struct { port: u16 = 8080, name: []const u8 = "local" };

/// Shows each field of a struct, whatever they are.
fn showFields(value: anytype) void {
    inline for (@typeInfo(@TypeOf(value)).@"struct".field_names) |name| {
        std.debug.print("{s} = {any}\n", .{ name, @TypeOf(@field(value, name)) });
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var words: Stack([]const u8) = .{};
    defer words.deinit(gpa);
    try words.push(gpa, "one");
    try words.push(gpa, "two");
    std.debug.print("came out: {s}\n", .{words.pop().?});

    const pair: Pair(u8, bool) = .{ .first = 7, .second = true };
    std.debug.print("pair: {d} {any}\n", .{ pair.first, pair.second });

    std.debug.print("larger: {d}\n", .{larger(f64, 2.5, 1.5)});
    std.debug.print("double: {d}\n", .{double(@as(i8, -4))});
    std.debug.print("sum: {d}\n", .{sum(u32, &.{ 1, 2, 3 })});
    showFields(Settings{});
}
