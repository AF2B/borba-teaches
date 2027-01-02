//! Decisions: if and switch, which also give a value back.
const std = @import("std");

const adult_age = 18;
const senior_age = 60;

/// The larger of two numbers.
fn larger(a: i32, b: i32) i32 {
    return if (a > b) a else b;
}

/// The group of a person by age.
fn ageGroup(age: u8) []const u8 {
    if (age < adult_age) {
        return "young";
    } else if (age < senior_age) {
        return "adult";
    } else {
        return "senior";
    }
}

/// Whether a person may enter.
fn mayEnter(age: u8, has_ticket: bool) bool {
    return has_ticket and age >= adult_age;
}

/// What a grade from 0 to 10 means.
fn gradeName(grade: u8) []const u8 {
    return switch (grade) {
        0 => "zero",
        1...4 => "below average",
        5, 6 => "average",
        7...10 => "above average",
        else => "no such grade",
    };
}

/// The price of a delivery by distance.
fn deliveryPrice(distance: u32) u32 {
    const near = 10;
    return price: {
        if (distance == 0) break :price 0;
        if (distance < near) break :price 5;
        break :price 5 + distance;
    };
}

/// The sign of a number: -1, 0 or 1.
fn sign(number: i32) i32 {
    return switch (std.math.order(number, 0)) {
        .lt => -1,
        .eq => 0,
        .gt => 1,
    };
}

pub fn main() void {
    std.debug.print("larger: {d}\n", .{larger(3, 8)});
    std.debug.print("30 years: {s}\n", .{ageGroup(30)});
    std.debug.print("gets in: {any}\n", .{mayEnter(30, true)});
    std.debug.print("grade 7: {s}\n", .{gradeName(7)});
    std.debug.print("shipping: {d}\n", .{deliveryPrice(25)});
    std.debug.print("sign: {d}\n", .{sign(-4)});
}
