//! Failing on purpose: the errors that never happen on your computer.
const std = @import("std");

const Allocator = std.mem.Allocator;
const Io = std.Io;

/// People in the order they arrived, and a way to find each one.
const Registry = struct {
    names: std.ArrayList([]const u8) = .empty,
    places: std.array_hash_map.String(usize) = .empty,

    fn deinit(self: *Registry, allocator: Allocator) void {
        self.names.deinit(allocator);
        self.places.deinit(allocator);
        self.* = undefined;
    }

    /// Wrong: when the second request fails, the first change stays.
    fn addCareless(self: *Registry, allocator: Allocator, name: []const u8) Allocator.Error!void {
        try self.names.append(allocator, name);
        try self.places.put(allocator, name, self.names.items.len - 1);
    }

    /// Asks for everything first. After that, nothing can fail.
    fn add(self: *Registry, allocator: Allocator, name: []const u8) Allocator.Error!void {
        try self.names.ensureUnusedCapacity(allocator, 1);
        try self.places.ensureUnusedCapacity(allocator, 1);

        self.places.putAssumeCapacity(name, self.names.items.len);
        self.names.appendAssumeCapacity(name);
    }

    fn isConsistent(self: Registry) bool {
        return self.names.items.len == self.places.count();
    }
};

const Way = enum { careless, careful };

/// Adds names with an allocator that fails at one request, for each possible
/// request. Returns how many times the registry was left half changed.
fn countHalfChanges(allocator: Allocator, way: Way) Allocator.Error!u32 {
    const names = [_][]const u8{ "ana", "bia", "caio", "davi", "eva", "gil", "hugo", "iara", "joao" };
    var half_changes: u32 = 0;
    for (0..1000) |fail_index| {
        var failing: std.testing.FailingAllocator = .init(allocator, .{
            .fail_index = fail_index,
            .resize_fail_index = 0,
        });
        const unreliable = failing.allocator();
        var registry: Registry = .{};
        defer registry.deinit(unreliable);

        const failed = for (names) |name| {
            const result = switch (way) {
                .careless => registry.addCareless(unreliable, name),
                .careful => registry.add(unreliable, name),
            };
            result catch break true;
        } else false;
        if (!registry.isConsistent()) half_changes += 1;
        // With this many requests allowed, nothing fails anymore.
        if (!failed) return half_changes;
    }
    return half_changes;
}

fn writeReport(writer: *Io.Writer, names: []const []const u8) Io.Writer.Error!void {
    for (names, 1..) |name, number| try writer.print("{d}. {s}\n", .{ number, name });
}

/// Writes the report in a place that is full after `room` bytes.
fn reportFits(room: usize, buffer: []u8) bool {
    var writer: Io.Writer = .fixed(buffer[0..room]);
    writeReport(&writer, &.{ "ana", "bia" }) catch |err| switch (err) {
        error.WriteFailed => return false,
    };
    return true;
}

/// The real files, until a write or a sync that fails.
const FaultyIo = struct {
    // SAFETY: `init` fills it before anyone calls the functions below.
    threadlocal var real: Io = undefined;
    threadlocal var calls_left: usize = 0;

    /// Copies the table of functions and exchanges two of them.
    fn init(table: *Io.VTable, io: Io, calls: usize) Io {
        real = io;
        calls_left = calls;
        table.* = io.vtable.*;
        table.fileWritePositional = writePositional;
        table.fileSync = sync;
        return .{ .userdata = io.userdata, .vtable = table };
    }

    fn mayGoOn() bool {
        if (calls_left == 0) return false;
        calls_left -= 1;
        return true;
    }

    fn writePositional(
        userdata: ?*anyopaque,
        file: Io.File,
        header: []const u8,
        data: []const []const u8,
        splat: usize,
        offset: u64,
    ) Io.File.WritePositionalError!usize {
        if (!mayGoOn()) return error.NoSpaceLeft;
        return real.vtable.fileWritePositional(userdata, file, header, data, splat, offset);
    }

    fn sync(userdata: ?*anyopaque, file: Io.File) Io.File.SyncError!void {
        if (!mayGoOn()) return error.InputOutput;
        return real.vtable.fileSync(userdata, file);
    }
};

/// Writes over the file that is there.
fn saveOver(io: Io, directory: Io.Dir, name: []const u8, text: []const u8) !void {
    const file = try directory.createFile(io, name, .{});
    defer file.close(io);
    try file.writePositionalAll(io, text, 0);
    try file.sync(io);
}

/// Writes a file aside, and exchanges the two only when it is ready.
fn saveAside(io: Io, directory: Io.Dir, name: []const u8, text: []const u8) !void {
    var file = try directory.createFileAtomic(io, name, .{ .replace = true });
    defer file.deinit(io);
    try file.file.writePositionalAll(io, text, 0);
    try file.file.sync(io);
    try file.replace(io);
}

/// What is in the file after a save that fails in some call.
fn contentAfter(
    comptime save: anytype,
    io: Io,
    calls: usize,
    buffer: []u8,
) ![]u8 {
    const name = "notes.txt";
    const here = Io.Dir.cwd();
    defer here.deleteFile(io, name) catch |err| std.log.warn("{s}: {t}", .{ name, err });
    try saveOver(io, here, name, "before");

    // SAFETY: `FaultyIo.init` fills it on the next line.
    var table: Io.VTable = undefined;
    const faulty: Io = FaultyIo.init(&table, io, calls);
    save(faulty, here, name, "after") catch |err| switch (err) {
        error.NoSpaceLeft, error.InputOutput => {}, // The fault we asked for.
        else => |other| return other,
    };
    return here.readFile(io, name, buffer);
}

test "the careful way never leaves half a change" {
    try std.testing.expectEqual(0, try countHalfChanges(std.testing.allocator, .careful));
}

test "the file always has the old text or the new one" {
    var buffer: [16]u8 = undefined;
    for (0..4) |calls| {
        const text = try contentAfter(saveAside, std.testing.io, calls, &buffer);
        const expected = if (calls < 2) "before" else "after";
        try std.testing.expectEqualStrings(expected, text);
    }
}

pub fn main(init: std.process.Init) !void {
    std.debug.print("half done: {d} and {d}\n", .{
        try countHalfChanges(init.gpa, .careless),
        try countHalfChanges(init.gpa, .careful),
    });

    var buffer: [16]u8 = undefined;
    std.debug.print("over it: \"{s}\"\n", .{try contentAfter(saveOver, init.io, 0, &buffer)});
    std.debug.print("beside it: \"{s}\"\n", .{try contentAfter(saveAside, init.io, 0, &buffer)});
}
