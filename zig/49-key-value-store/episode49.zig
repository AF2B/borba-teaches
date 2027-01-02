//! A store that remembers: every change goes to the end of one file.
const std = @import("std");
const record = @import("record.zig");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const file_name = "data.log";

/// Where the newest record of a key is.
const Place = struct { offset: u64, size: usize };

pub const Store = struct {
    /// The folder, opened as a file: to lock it and to sync it.
    folder: Io.File,
    directory: Io.Dir,
    file: Io.File,
    end: u64 = 0,
    places: std.array_hash_map.String(Place) = .empty,
    /// A change failed halfway. Only opening again tells what is on the disk.
    uncertain: bool = false,

    /// Opens the store of a folder, and finds out where everything is.
    pub fn open(io: Io, allocator: Allocator, directory: Io.Dir) !Store {
        const folder = try directory.openFile(io, ".", .{
            .lock = .exclusive,
            .lock_nonblocking = true,
        });
        errdefer folder.close(io);
        const file = try directory.createFile(io, file_name, .{ .read = true, .truncate = false });
        errdefer file.close(io);
        try folder.sync(io);

        var self: Store = .{ .folder = folder, .directory = directory, .file = file };
        errdefer self.forgetAll(allocator);
        try self.recover(io, allocator);
        return self;
    }

    pub fn close(self: *Store, io: Io, allocator: Allocator) void {
        self.forgetAll(allocator);
        self.file.close(io);
        self.folder.close(io);
        // SAFETY: nobody uses a store after closing it.
        self.* = undefined;
    }

    /// Reads the file from the start, and cuts a last record that is not whole.
    fn recover(self: *Store, io: Io, allocator: Allocator) !void {
        const buffer = try allocator.alloc(u8, record.largest);
        defer allocator.free(buffer);
        var reader = self.file.reader(io, buffer);
        const input = &reader.interface;

        while (true) switch (record.read(input.buffered())) {
            .record => |found| {
                try self.remember(allocator, found);
                input.toss(found.size());
            },
            .incomplete => if (!try readMore(input)) break,
            .corrupted => if (try hasRecordAhead(input)) return error.Damaged else break,
        };
        if (try self.file.length(io) > self.end) {
            try self.file.setLength(io, self.end);
            try self.file.sync(io);
        }
    }

    fn remember(self: *Store, allocator: Allocator, found: record.Record) Allocator.Error!void {
        if (found.value == null) {
            self.forget(allocator, found.key);
        } else {
            const key = try self.reserve(allocator, found.key);
            self.keep(allocator, key, .{ .offset = self.end, .size = found.size() });
        }
        self.end += found.size();
    }

    /// Keeps a value. When this returns without an error, it is on the disk.
    pub fn put(
        self: *Store,
        io: Io,
        allocator: Allocator,
        key: []const u8,
        value: []const u8,
    ) !void {
        // What may fail for lack of memory comes before the disk.
        const own_key = try self.reserve(allocator, key);
        errdefer allocator.free(own_key);
        const place = try self.append(io, allocator, .{ .key = key, .value = value });
        self.keep(allocator, own_key, place);
    }

    /// Returns whether the key was there.
    pub fn remove(self: *Store, io: Io, allocator: Allocator, key: []const u8) !bool {
        if (!self.places.contains(key)) return false;
        _ = try self.append(io, allocator, .{ .key = key, .value = null });
        self.forget(allocator, key);
        return true;
    }

    /// Writes a record after the last one.
    fn append(self: *Store, io: Io, allocator: Allocator, new: record.Record) !Place {
        if (self.uncertain) return error.Uncertain;
        const bytes = try allocator.alloc(u8, new.size());
        defer allocator.free(bytes);
        var writer: Io.Writer = .fixed(bytes);
        try record.write(&writer, new);

        self.uncertain = true;
        try self.file.writePositionalAll(io, bytes, self.end);
        try self.file.sync(io);
        self.uncertain = false;

        defer self.end += bytes.len;
        return .{ .offset = self.end, .size = bytes.len };
    }

    /// Returns a copy of the value, which the caller frees.
    pub fn get(self: Store, io: Io, allocator: Allocator, key: []const u8) !?[]u8 {
        const place = self.places.get(key) orelse return null;
        const bytes = try self.load(io, allocator, place);
        defer allocator.free(bytes);
        const value = record.read(bytes).record.value orelse return error.Damaged;
        return try allocator.dupe(u8, value);
    }

    /// The bytes of a whole record, already checked.
    fn load(self: Store, io: Io, allocator: Allocator, place: Place) ![]u8 {
        const bytes = try allocator.alloc(u8, place.size);
        errdefer allocator.free(bytes);
        const amount = try self.file.readPositionalAll(io, bytes, place.offset);
        return switch (record.read(bytes[0..amount])) {
            .record => bytes,
            .incomplete, .corrupted => error.Damaged,
        };
    }

    /// Writes aside only what still matters, and exchanges the files.
    pub fn compact(self: *Store, io: Io, allocator: Allocator) !void {
        if (self.uncertain) return error.Uncertain;
        var new = try self.directory.createFileAtomic(io, file_name, .{ .replace = true });
        defer new.deinit(io);
        const offsets = try allocator.alloc(u64, self.places.count());
        defer allocator.free(offsets);

        var end: u64 = 0;
        for (self.places.values(), offsets) |place, *offset| {
            const bytes = try self.load(io, allocator, place);
            defer allocator.free(bytes);
            try new.file.writePositionalAll(io, bytes, end);
            offset.* = end;
            end += bytes.len;
        }
        try new.file.sync(io);

        self.uncertain = true;
        try new.replace(io);
        try self.folder.sync(io);
        const file = try self.directory.openFile(io, file_name, .{ .mode = .read_write });
        self.file.close(io);
        self.file = file;
        self.end = end;
        for (self.places.values(), offsets) |*place, offset| place.offset = offset;
        self.uncertain = false;
    }

    /// Makes room for a key, and copies it. After this, `keep` cannot fail.
    fn reserve(self: *Store, allocator: Allocator, key: []const u8) Allocator.Error![]u8 {
        try self.places.ensureUnusedCapacity(allocator, 1);
        return allocator.dupe(u8, key);
    }

    fn keep(self: *Store, allocator: Allocator, own_key: []u8, place: Place) void {
        const entry = self.places.getOrPutAssumeCapacity(own_key);
        if (entry.found_existing) allocator.free(own_key);
        entry.value_ptr.* = place;
    }

    fn forget(self: *Store, allocator: Allocator, key: []const u8) void {
        const entry = self.places.fetchSwapRemove(key) orelse return;
        allocator.free(entry.key);
    }

    fn forgetAll(self: *Store, allocator: Allocator) void {
        for (self.places.keys()) |key| allocator.free(key);
        self.places.deinit(allocator);
    }
};

/// Returns false when the file has nothing else.
fn readMore(input: *Io.Reader) error{ReadFailed}!bool {
    const before = input.bufferedLen();
    input.fill(input.buffer.len) catch |err| switch (err) {
        error.EndOfStream => {},
        error.ReadFailed => |failure| return failure,
    };
    return input.bufferedLen() > before;
}

/// Whether there is a whole record after the damage. A power cut only damages
/// the end, so something else happened to this file.
fn hasRecordAhead(input: *Io.Reader) error{ReadFailed}!bool {
    while (true) switch (record.read(input.buffered())) {
        .record => return true,
        .corrupted => input.toss(1),
        .incomplete => if (!try readMore(input)) return false,
    };
}

const Command = enum { put, get, remove, list, compact };

const usage =
    \\put <key> <value>
    \\get <key>
    \\remove <key>
    \\list
    \\compact
    \\
;

fn run(
    store: *Store,
    io: Io,
    allocator: Allocator,
    words: []const []const u8,
    out: *Io.Writer,
) !void {
    if (words.len == 0) return error.BadCommand;
    const command = std.meta.stringToEnum(Command, words[0]) orelse return error.BadCommand;
    const expected: usize = switch (command) {
        .put => 3,
        .get, .remove => 2,
        .list, .compact => 1,
    };
    if (words.len != expected) return error.BadCommand;

    switch (command) {
        .put => try store.put(io, allocator, words[1], words[2]),
        .get => {
            const value = try store.get(io, allocator, words[1]) orelse return error.NotFound;
            defer allocator.free(value);
            try out.print("{s}\n", .{value});
        },
        .remove => if (!try store.remove(io, allocator, words[1])) return error.NotFound,
        .list => for (store.places.keys()) |key| try out.print("{s}\n", .{key}),
        .compact => try store.compact(io, allocator),
    }
}

/// A small story in a folder that is gone at the end.
fn demonstrate(io: Io, allocator: Allocator, out: *Io.Writer) !void {
    const here = Io.Dir.cwd();
    const name = "demo.tmp";
    var directory = try here.createDirPathOpen(io, name, .{});
    defer here.deleteTree(io, name) catch |err| std.log.warn("{s}: {t}", .{ name, err });
    defer directory.close(io);

    {
        var store: Store = try .open(io, allocator, directory);
        defer store.close(io, allocator);
        try store.put(io, allocator, "lion", "roar");
        try store.put(io, allocator, "crow", "caws");
        try store.put(io, allocator, "lion", "rumble");
        try out.print("written: {d} bytes\n", .{store.end});
        // The power ends here, in the middle of the last record.
        try store.file.setLength(io, store.end - 3);
    }

    var store: Store = try .open(io, allocator, directory);
    defer store.close(io, allocator);
    try out.print("back again: {d} bytes, lion says ", .{store.end});
    try run(&store, io, allocator, &.{ "get", "lion" }, out);
}

pub fn main(init: std.process.Init) !void {
    var buffer: [256]u8 = undefined;
    var stdout = Io.File.stdout().writer(init.io, &buffer);
    const out = &stdout.interface;
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    if (arguments.len == 1) {
        try demonstrate(init.io, init.gpa, out);
        return out.flush();
    }

    var directory = try Io.Dir.cwd().createDirPathOpen(init.io, "database", .{});
    defer directory.close(init.io);
    var store: Store = try .open(init.io, init.gpa, directory);
    defer store.close(init.io, init.gpa);
    run(&store, init.io, init.gpa, arguments[1..], out) catch |err| switch (err) {
        error.BadCommand => try out.writeAll(usage),
        error.NotFound => try out.writeAll("(nothing)\n"),
        else => |other| return other,
    };
    try out.flush();
}

test {
    _ = @import("tests.zig");
}
