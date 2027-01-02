//! Tagged unions: one value that may have one of several shapes.
const std = @import("std");

const Shape = union(enum) {
    circle: f64,
    rectangle: struct { width: f64, height: f64 },
    empty,

    /// The space that the shape covers.
    fn area(self: Shape) f64 {
        return switch (self) {
            .circle => |radius| std.math.pi * radius * radius,
            .rectangle => |sides| sides.width * sides.height,
            .empty => 0,
        };
    }

    /// Changes the size and keeps the proportions.
    fn scale(self: *Shape, factor: f64) void {
        switch (self.*) {
            .circle => |*radius| radius.* *= factor,
            .rectangle => |*sides| {
                sides.width *= factor;
                sides.height *= factor;
            },
            .empty => {},
        }
    }
};

const Payment = union(enum) {
    cash,
    card: []const u8,
    transfer: struct { bank: u16, account: u32 },
};

/// A line that explains how somebody paid.
fn describe(buffer: []u8, payment: Payment) ![]u8 {
    return switch (payment) {
        .cash => std.mem.print(buffer, "em dinheiro", .{}),
        .card => |last_digits| std.mem.print(buffer, "cartão {s}", .{last_digits}),
        .transfer => |to| std.mem.print(buffer, "banco {d}", .{to.bank}),
    };
}

const Expression = union(enum) {
    number: i64,
    add: Pair,
    multiply: Pair,

    const Pair = struct { *const Expression, *const Expression };

    /// The result of the whole expression.
    fn evaluate(self: Expression) i64 {
        return switch (self) {
            .number => |value| value,
            .add => |sides| sides[0].evaluate() + sides[1].evaluate(),
            .multiply => |sides| sides[0].evaluate() * sides[1].evaluate(),
        };
    }
};

pub fn main() !void {
    var shape: Shape = .{ .rectangle = .{ .width = 2, .height = 3 } };
    std.debug.print("área: {d}\n", .{shape.area()});
    shape.scale(10);
    std.debug.print("maior: {d}\n", .{shape.area()});

    var buffer: [64]u8 = undefined;
    std.debug.print("{s}\n", .{try describe(&buffer, .{ .card = "1234" })});
    std.debug.print("{s}\n", .{try describe(&buffer, .cash)});

    const two: Expression = .{ .number = 2 };
    const sum: Expression = .{ .add = .{ &two, &two } };
    const product: Expression = .{ .multiply = .{ &sum, &two } };
    std.debug.print("(2 + 2) * 2 = {d}\n", .{product.evaluate()});
}
