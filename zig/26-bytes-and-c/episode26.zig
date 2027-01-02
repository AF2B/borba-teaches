//! Bytes: how values sit in memory, and how to agree with C and with files.
const std = @import("std");

/// Zig chooses the order of the fields.
const Loose = struct { a: u8, b: u32, c: u8 };

/// The fields follow the order and the gaps of C.
const Fixed = extern struct { a: u8, b: u32, c: u8 };

/// Eight answers of yes or no in one byte.
const Permissions = packed struct(u8) {
    read: bool = false,
    write: bool = false,
    run: bool = false,
    _: u5 = 0,
};

/// The start of a made-up image file.
const Header = struct {
    width: u16,
    height: u16,

    const size = 4;

    /// Reads the header from bytes, with the big end first.
    fn read(bytes: *const [size]u8) Header {
        return .{
            .width = std.mem.readInt(u16, bytes[0..2], .big),
            .height = std.mem.readInt(u16, bytes[2..4], .big),
        };
    }
};

/// The size of a text that ends in zero, counted by hand.
fn lengthOf(text: [*:0]const u8) usize {
    var length: usize = 0;
    while (text[length] != 0) length += 1;
    return length;
}

/// Adds four pairs of numbers at once.
fn addFour(a: @Vector(4, i32), b: @Vector(4, i32)) @Vector(4, i32) {
    return a + b;
}

pub fn main() void {
    std.debug.print("tamanhos: {d} e {d}\n", .{ @sizeOf(Loose), @sizeOf(Fixed) });

    const permissions: Permissions = .{ .read = true, .run = true };
    std.debug.print("permissões: {b:0>8}\n", .{@backingInt(permissions)});

    const header: Header = .read(&.{ 0x03, 0x20, 0x02, 0x58 });
    std.debug.print("imagem: {d}x{d}\n", .{ header.width, header.height });

    std.debug.print("letras: {d}\n", .{lengthOf("casa")});
    std.debug.print("somas: {any}\n", .{addFour(.{ 1, 2, 3, 4 }, .{ 10, 20, 30, 40 })});
}
