//! Stack and heap: where values live and who gives the memory back.
const std = @import("std");

const Allocator = std.mem.Allocator;

const Point = struct { x: i32, y: i32 };

/// Lives as long as the program.
var visits: u32 = 0;

/// Counts a visit.
fn visit() u32 {
    visits += 1;
    return visits;
}

/// A list with the squares of 0, 1, 2 and so on. The caller frees it.
fn squares(allocator: Allocator, count: usize) Allocator.Error![]u64 {
    const numbers = try allocator.alloc(u64, count);
    for (numbers, 0..) |*number, index| number.* = index * index;
    return numbers;
}

/// A point that outlives the function. The caller destroys it.
fn createPoint(allocator: Allocator, x: i32, y: i32) Allocator.Error!*Point {
    const point = try allocator.create(Point);
    point.* = .{ .x = x, .y = y };
    return point;
}

/// The sum of squares. It gives back all the memory that it asked for.
fn sumOfSquares(allocator: Allocator, count: usize) Allocator.Error!u64 {
    const numbers = try squares(allocator, count);
    defer allocator.free(numbers);

    var sum: u64 = 0;
    for (numbers) |number| sum += number;
    return sum;
}

/// How many pieces of memory nobody gave back.
fn countLeaks(forget: bool) Allocator.Error!usize {
    var safe: std.heap.SafeAllocator = .init(std.heap.page_allocator, .{});
    const allocator = safe.allocator();

    const numbers = try squares(allocator, 4);
    if (!forget) allocator.free(numbers);
    return safe.deinitLog(false);
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    const numbers = try squares(gpa, 5);
    defer gpa.free(numbers);
    std.debug.print("quadrados: {any}\n", .{numbers});

    const point = try createPoint(gpa, 3, 4);
    defer gpa.destroy(point);
    std.debug.print("ponto: {d}, {d}\n", .{ point.x, point.y });

    std.debug.print("soma: {d}\n", .{try sumOfSquares(gpa, 10)});
    std.debug.print("esquecidos: {d}\n", .{try countLeaks(true)});
    std.debug.print("visitas: {d}\n", .{visit()});
}
