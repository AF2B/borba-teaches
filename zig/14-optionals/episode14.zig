//! Optionals: a value that may be missing, and says so in its type.
const std = @import("std");

const default_port = 8080;
const users = [_][]const u8{ "ana", "bia", "caio" };

/// The place of a user in the list.
fn findUser(name: []const u8) ?usize {
    for (users, 0..) |user, index| {
        if (std.mem.eql(u8, user, name)) return index;
    }
    return null;
}

/// A greeting for who is in the list and for who is not.
fn greet(name: []const u8) []const u8 {
    if (findUser(name)) |index| {
        return if (index == 0) "olá, primeira pessoa" else "olá";
    } else {
        return "não conheço você";
    }
}

/// The port that somebody chose, or the usual one.
fn portOr(chosen: ?u16) u16 {
    return chosen orelse default_port;
}

/// The user after another one. There is none after the last.
fn userAfter(name: []const u8) ?[]const u8 {
    const index = findUser(name) orelse return null;
    if (index + 1 == users.len) return null;
    return users[index + 1];
}

const Node = struct {
    value: u32,
    next: ?*const Node = null,

    /// The sum of this value and all the next ones.
    fn sum(self: *const Node) u32 {
        var total: u32 = 0;
        var current: ?*const Node = self;
        while (current) |node| : (current = node.next) {
            total += node.value;
        }
        return total;
    }
};

pub fn main() void {
    std.debug.print("bia: {any}\n", .{findUser("bia")});
    std.debug.print("{s}\n", .{greet("ana")});
    std.debug.print("{s}\n", .{greet("davi")});
    std.debug.print("porta: {d}\n", .{portOr(null)});
    std.debug.print("depois da ana: {s}\n", .{userAfter("ana") orelse "ninguém"});

    const last: Node = .{ .value = 3 };
    const middle: Node = .{ .value = 2, .next = &last };
    const first: Node = .{ .value = 1, .next = &middle };
    std.debug.print("soma: {d}\n", .{first.sum()});
}
