//! Errors: a failure is a value, and the type says which ones may come.
const std = @import("std");

const max_age = 130;

const AgeError = error{ NotANumber, OutOfRange };

/// Reads an age from a text.
fn parseAge(text: []const u8) AgeError!u8 {
    const age = std.fmt.parseInt(u8, text, 10) catch |err| switch (err) {
        error.InvalidCharacter => return error.NotANumber,
        error.Overflow => return error.OutOfRange,
    };
    if (age > max_age) return error.OutOfRange;
    return age;
}

/// The difference between two ages, when both are valid.
fn ageGap(first: []const u8, second: []const u8) AgeError!u8 {
    const a = try parseAge(first);
    const b = try parseAge(second);
    return @max(a, b) - @min(a, b);
}

/// The age, or zero when it is not valid.
fn ageOrZero(text: []const u8) u8 {
    return parseAge(text) catch 0;
}

/// What to tell a person about what was typed.
fn explain(text: []const u8) []const u8 {
    if (parseAge(text)) |_| {
        return "idade válida";
    } else |err| switch (err) {
        error.NotANumber => return "digite só números",
        error.OutOfRange => return "confira a idade",
    }
}

const StockError = error{OutOfStock};
const SaleError = AgeError || StockError;

/// Sells one unit to whoever has the age for it.
fn sell(stock: u32, age: []const u8) SaleError!u32 {
    _ = try parseAge(age);
    if (stock == 0) return error.OutOfStock;
    return stock - 1;
}

pub fn main() !void {
    std.debug.print("idade: {d}\n", .{try parseAge("42")});
    std.debug.print("diferença: {d}\n", .{try ageGap("42", "17")});
    std.debug.print("x vale {d}\n", .{ageOrZero("x")});
    std.debug.print("200: {s}\n", .{explain("200")});
    std.debug.print("venda: {any}\n", .{sell(0, "42")});
}
