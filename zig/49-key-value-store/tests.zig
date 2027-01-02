//! Everything that may go wrong with the store, one case at a time.
const std = @import("std");
const Store = @import("episode49.zig").Store;

const Io = std.Io;
const gpa = std.testing.allocator;
const real_io = std.testing.io;
const file_name = "data.log";

/// One change. Without a value, the key is removed.
const Change = struct { key: []const u8, value: ?[]const u8 };

const story = [_]Change{
    .{ .key = "gato", .value = "miau" },
    .{ .key = "pato", .value = "quac" },
    .{ .key = "gato", .value = "ronrom" },
    .{ .key = "pato", .value = null },
    .{ .key = "vaca", .value = "" },
};
const keys = [_][]const u8{ "gato", "pato", "vaca", "rato" };

fn apply(store: *Store, io: Io, change: Change) !void {
    if (change.value) |value| {
        try store.put(io, gpa, change.key, value);
    } else {
        _ = try store.remove(io, gpa, change.key);
    }
}

/// What a key should have after some changes: the slow and obvious way.
fn valueAfter(changes: []const Change, key: []const u8) ?[]const u8 {
    var value: ?[]const u8 = null;
    for (changes) |change| {
        if (std.mem.eql(u8, change.key, key)) value = change.value;
    }
    return value;
}

fn expectState(store: Store, changes: []const Change) !void {
    for (keys) |key| {
        const found = try store.get(real_io, gpa, key);
        defer if (found) |value| gpa.free(value);
        try std.testing.expectEqualDeep(valueAfter(changes, key), found);
    }
}

/// The bytes of the whole story, and where each record ends.
const Written = struct {
    bytes: []u8,
    ends: [story.len]u64,

    fn init(directory: Io.Dir) !Written {
        var store: Store = try .open(real_io, gpa, directory);
        defer store.close(real_io, gpa);
        var ends: [story.len]u64 = undefined;
        for (story, &ends) |change, *end| {
            try apply(&store, real_io, change);
            end.* = store.end;
        }
        const bytes = try directory.readFileAlloc(real_io, file_name, gpa, .unlimited);
        return .{ .bytes = bytes, .ends = ends };
    }

    /// How many changes are whole in the first bytes of the file.
    fn wholeIn(self: Written, len: usize) usize {
        var count: usize = 0;
        for (self.ends) |end| {
            if (end <= len) count += 1;
        }
        return count;
    }
};

test "cut the file at every byte" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const written: Written = try .init(temporary.dir);
    defer gpa.free(written.bytes);

    for (0..written.bytes.len + 1) |len| {
        try temporary.dir.writeFile(real_io, .{
            .sub_path = file_name,
            .data = written.bytes[0..len],
        });
        const whole = story[0..written.wholeIn(len)];
        {
            var store: Store = try .open(real_io, gpa, temporary.dir);
            defer store.close(real_io, gpa);
            try expectState(store, whole);
            try std.testing.expectEqual(store.end, try store.file.length(real_io));
            try store.put(real_io, gpa, "rato", "squi");
        }
        var store: Store = try .open(real_io, gpa, temporary.dir);
        defer store.close(real_io, gpa);
        const rat = (try store.get(real_io, gpa, "rato")).?;
        defer gpa.free(rat);
        try std.testing.expectEqualStrings("squi", rat);
    }
}

test "damage every byte" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    const written: Written = try .init(temporary.dir);
    defer gpa.free(written.bytes);
    const last_start = written.ends[story.len - 2];

    for (0..written.bytes.len) |index| {
        written.bytes[index] ^= 1;
        defer written.bytes[index] ^= 1;
        try temporary.dir.writeFile(real_io, .{ .sub_path = file_name, .data = written.bytes });
        if (index < last_start) {
            const result = Store.open(real_io, gpa, temporary.dir);
            try std.testing.expectError(error.Damaged, result);
            const untouched = try temporary.dir.readFileAlloc(
                real_io,
                file_name,
                gpa,
                .unlimited,
            );
            defer gpa.free(untouched);
            try std.testing.expectEqualSlices(u8, written.bytes, untouched);
        } else {
            var store: Store = try .open(real_io, gpa, temporary.dir);
            defer store.close(real_io, gpa);
            try expectState(store, story[0 .. story.len - 1]);
        }
    }
}

test "many changes, against a list" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    var store: Store = try .open(real_io, gpa, temporary.dir);
    defer store.close(real_io, gpa);

    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    const values = [_]?[]const u8{ "a", "bb", "", null };
    var changes: [300]Change = undefined;
    for (&changes, 1..) |*change, count| {
        change.* = .{
            .key = keys[random.uintLessThan(usize, keys.len)],
            .value = values[random.uintLessThan(usize, values.len)],
        };
        try apply(&store, real_io, change.*);
        if (random.uintLessThan(u8, 20) == 0) try store.compact(real_io, gpa);
        if (random.uintLessThan(u8, 20) == 0) {
            store.close(real_io, gpa);
            store = try .open(real_io, gpa, temporary.dir);
        }
        try expectState(store, changes[0..count]);
    }
}

/// The real files, until a write, a sync or a rename that fails.
const FaultyIo = struct {
    // SAFETY: `init` fills it before anyone calls the functions below.
    threadlocal var real: Io = undefined;
    threadlocal var calls_left: usize = 0;

    fn init(table: *Io.VTable, io: Io, calls: usize) Io {
        real = io;
        calls_left = calls;
        table.* = io.vtable.*;
        table.fileWritePositional = writePositional;
        table.fileSync = sync;
        table.dirRename = rename;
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

    fn rename(
        userdata: ?*anyopaque,
        old_directory: Io.Dir,
        old_path: []const u8,
        new_directory: Io.Dir,
        new_path: []const u8,
    ) Io.Dir.RenameError!void {
        if (!mayGoOn()) return error.AccessDenied;
        return real.vtable.dirRename(userdata, old_directory, old_path, new_directory, new_path);
    }
};

const Action = enum { put, compact };
const extra: Change = .{ .key = "rato", .value = "squi" };

/// Returns whether the action got to the end.
fn attempt(store: *Store, io: Io, action: Action) bool {
    switch (action) {
        .put => apply(store, io, extra) catch return false,
        .compact => store.compact(io, gpa) catch return false,
    }
    return true;
}

test "every call to the disk may fail" {
    for (std.enums.values(Action)) |action| {
        for (0..100) |calls| {
            var temporary = std.testing.tmpDir(.{});
            defer temporary.cleanup();
            const written: Written = try .init(temporary.dir);
            gpa.free(written.bytes);

            var done = false;
            {
                var store: Store = try .open(real_io, gpa, temporary.dir);
                defer store.close(real_io, gpa);
                // SAFETY: `FaultyIo.init` fills it on the next line.
                var table: Io.VTable = undefined;
                done = attempt(&store, FaultyIo.init(&table, real_io, calls), action);
            }
            var store: Store = try .open(real_io, gpa, temporary.dir);
            defer store.close(real_io, gpa);
            const with_extra = store.places.contains(extra.key);
            try expectState(store, if (with_extra) &(story ++ .{extra}) else &story);
            if (done and action == .put) try std.testing.expect(with_extra);
            if (done) break;
        } else return error.NeverFinished;
    }
}

test "after a failure, no change is accepted" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    var store: Store = try .open(real_io, gpa, temporary.dir);
    defer store.close(real_io, gpa);
    // SAFETY: `FaultyIo.init` fills it on the next line.
    var table: Io.VTable = undefined;
    try std.testing.expect(!attempt(&store, FaultyIo.init(&table, real_io, 1), .put));
    try std.testing.expectError(error.Uncertain, apply(&store, real_io, extra));
}

test "one store at a time" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    var store: Store = try .open(real_io, gpa, temporary.dir);
    defer store.close(real_io, gpa);
    try std.testing.expectError(error.WouldBlock, Store.open(real_io, gpa, temporary.dir));
}

fn openAndChange(allocator: std.mem.Allocator, directory: Io.Dir) !void {
    var store: Store = try .open(real_io, allocator, directory);
    defer store.close(real_io, allocator);
    try store.put(real_io, allocator, "gato", "miau");
    _ = try store.remove(real_io, allocator, "gato");
    try store.put(real_io, allocator, "pato", "quac");
    try store.compact(real_io, allocator);
}

test "every request for memory may fail" {
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    try std.testing.checkAllAllocationFailures(gpa, openAndChange, .{temporary.dir});
}
