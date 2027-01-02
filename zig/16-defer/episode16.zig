//! Defer: say how to clean up right where you make the mess.
const std = @import("std");

const print = std.debug.print;

/// Uses something that must be closed.
fn useDoor() void {
    print("open\n", .{});
    defer print("close\n", .{});

    print("use\n", .{});
}

/// Leaves things in the opposite order.
fn dress() void {
    print("sock on\n", .{});
    defer print("sock off\n", .{});

    print("shoe on\n", .{});
    defer print("shoe off\n", .{});
}

/// Cleans up at the end of each turn of the loop.
fn visitRooms() void {
    for (1..3) |room| {
        print("enter {d}\n", .{room});
        defer print("leave {d}\n", .{room});
    }
    print("end\n", .{});
}

const Room = struct {
    lights: bool = false,
    door: bool = false,

    /// Opens the room, or leaves everything as it was.
    fn open(self: *Room, has_key: bool) error{NoKey}!void {
        self.lights = true;
        errdefer self.lights = false;

        if (!has_key) return error.NoKey;
        self.door = true;
    }
};

pub fn main() !void {
    useDoor();
    dress();
    visitRooms();

    var room: Room = .{};
    try room.open(true);
    print("open: {any}\n", .{room.door});
}
