//! Allocators: whoever calls decides where the memory comes from.
const std = @import("std");

const Allocator = std.mem.Allocator;

/// The names in capital letters, in one line. The caller frees it.
fn shout(allocator: Allocator, names: []const []const u8) Allocator.Error![]u8 {
    const line = try std.mem.join(allocator, " ", names);
    defer allocator.free(line);
    return std.ascii.allocUpperString(allocator, line);
}

/// A report with many small texts. All of them go away together.
fn reportSize(parent: Allocator, lines: usize) Allocator.Error!usize {
    var arena: std.heap.ArenaAllocator = .init(parent);
    defer arena.deinit();
    const allocator = arena.allocator();

    var size: usize = 0;
    for (0..lines) |number| {
        const line = try allocator.print("linha {d}", .{number});
        size += line.len;
    }
    return size;
}

/// Uses only the memory that the caller lends, without the heap.
fn shoutInside(memory: []u8, names: []const []const u8) Allocator.Error![]u8 {
    var fixed: std.heap.FixedBufferAllocator = .init(memory);
    return shout(fixed.allocator(), names);
}

/// Two copies of a text. The caller frees both.
fn copyTwice(allocator: Allocator, text: []const u8) Allocator.Error![2][]u8 {
    const first = try allocator.dupe(u8, text);
    errdefer allocator.free(first);
    const second = try allocator.dupe(u8, text);
    return .{ first, second };
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    const loud = try shout(gpa, &.{ "ana", "bia" });
    defer gpa.free(loud);
    std.debug.print("{s}\n", .{loud});

    std.debug.print("letras: {d}\n", .{try reportSize(gpa, 100)});

    var memory: [64]u8 = undefined;
    std.debug.print("{s}\n", .{try shoutInside(&memory, &.{"davi"})});

    const copies = try copyTwice(gpa, "oi");
    defer for (copies) |copy| gpa.free(copy);
    std.debug.print("{s} {s}\n", .{ copies[0], copies[1] });
}
