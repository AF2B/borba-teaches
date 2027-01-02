//! Structs: several values under one name, with functions of their own.
const std = @import("std");

const Point = struct {
    x: f64,
    y: f64,

    const origin: Point = .{ .x = 0, .y = 0 };

    /// The distance to another point.
    fn distanceTo(self: Point, other: Point) f64 {
        return std.math.hypot(self.x - other.x, self.y - other.y);
    }

    /// Changes the place of the point.
    fn move(self: *Point, dx: f64, dy: f64) void {
        self.x += dx;
        self.y += dy;
    }
};

const Product = struct {
    name: []const u8,
    price: u32,
    amount: u32 = 0,

    /// A product that is not in stock yet.
    fn init(name: []const u8, price: u32) Product {
        return .{ .name = name, .price = price };
    }

    /// What all the units are worth.
    fn total(self: Product) u32 {
        return self.price * self.amount;
    }

    /// Adds units to the stock.
    fn add(self: *Product, units: u32) void {
        self.amount += units;
    }
};

const Line = struct {
    start: Point,
    end: Point,

    fn length(self: Line) f64 {
        return self.start.distanceTo(self.end);
    }
};

/// The smallest and the largest number. The slice must not be empty.
fn limits(numbers: []const i32) struct { i32, i32 } {
    return .{ std.mem.min(i32, numbers), std.mem.max(i32, numbers) };
}

pub fn main() void {
    var point: Point = .{ .x = 3, .y = 4 };
    std.debug.print("distância: {d}\n", .{point.distanceTo(.origin)});
    point.move(1, 1);
    std.debug.print("depois: {d}, {d}\n", .{ point.x, point.y });

    var coffee: Product = .init("café", 12);
    coffee.add(3);
    std.debug.print("{s}: {d}\n", .{ coffee.name, coffee.total() });

    const line: Line = .{ .start = .origin, .end = .{ .x = 0, .y = 2 } };
    std.debug.print("linha: {d}\n", .{line.length()});

    const smallest, const largest = limits(&.{ 5, -2, 9 });
    std.debug.print("de {d} a {d}\n", .{ smallest, largest });
}
