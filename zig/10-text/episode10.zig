//! Text: bytes in UTF-8, and the tools to look inside them.
const std = @import("std");

const greeting = "Olá, Zé!";
const poem =
    \\primeira linha
    \\  segunda, com "aspas"
;

/// How many letters a text has, which is not the number of bytes.
fn countLetters(text: []const u8) !usize {
    return std.unicode.utf8CountCodepoints(text);
}

/// Shows each letter and how many bytes it uses.
fn showLetters(text: []const u8) !void {
    const view: std.unicode.Utf8View = try .init(text);
    var letters = view.iterator();
    while (letters.nextCodepointSlice()) |letter| {
        std.debug.print("{s}:{d} ", .{ letter, letter.len });
    }
}

/// The sum of numbers separated by commas, such as "1, 2, 3".
fn sumList(text: []const u8) !u32 {
    var total: u32 = 0;
    var parts = std.mem.splitScalar(u8, text, ',');
    while (parts.next()) |part| {
        const number = std.mem.trim(u8, part, " ");
        total += try std.fmt.parseInt(u32, number, 10);
    }
    return total;
}

/// The user of an address such as "ana@example.com".
fn userOf(address: []const u8) ?[]const u8 {
    const user, _ = std.mem.cutScalar(u8, address, '@') orelse return null;
    return user;
}

/// Writes "name-number" in the memory of whoever calls.
fn writeCode(buffer: []u8, name: []const u8, number: u32) ![]u8 {
    return std.mem.print(buffer, "{s}-{d:0>4}", .{ name, number });
}

pub fn main() !void {
    std.debug.print("{s} tem {d} bytes e {d} letras\n", .{
        greeting,
        greeting.len,
        try countLetters(greeting),
    });
    std.debug.print("{s}\n", .{poem});
    std.debug.print("soma: {d}\n", .{try sumList("10, 20, 12")});
    std.debug.print("quem: {s}\n", .{userOf("ana@example.com") orelse "?"});

    var buffer: [32]u8 = undefined;
    std.debug.print("código: {s}\n", .{try writeCode(&buffer, "ZIG", 42)});
}
