//! Saving a file so that not even a power cut leaves half of it.
const std = @import("std");

const Io = std.Io;

/// One thing that a program asks of the disk.
const Step = enum {
    empty_file,
    write_file,
    sync_file,
    write_aside,
    sync_aside,
    rename,
    sync_folder,
};

/// What someone finds in the file after the computer comes back.
const Found = enum { nothing, half, old, new };

/// How much of a request reached the disk before the lights went out.
const Fate = enum { lost, half, whole };

const over_the_old: []const Step = &.{ .empty_file, .write_file, .sync_file };
const aside_in_a_hurry: []const Step = &.{ .write_aside, .rename };
const aside: []const Step = &.{ .write_aside, .sync_aside, .rename, .sync_folder };

const most_steps = 4;

/// Whether a request is already safe because of a sync that finished after it.
fn isSafe(steps: []const Step, index: usize) bool {
    const sync: Step = switch (steps[index]) {
        .empty_file, .write_file => .sync_file,
        .write_aside => .sync_aside,
        .rename => .sync_folder,
        .sync_file, .sync_aside, .sync_folder => return true,
    };
    return std.mem.findScalarPos(Step, steps, index, sync) != null;
}

/// What is in the file when each request had some fate.
fn replay(steps: []const Step, fates: []const Fate) Found {
    var file: Found = .old;
    var new_file: Found = .nothing;
    for (steps, fates) |step, fate| {
        if (fate == .lost) continue;
        switch (step) {
            .empty_file => file = .nothing,
            .write_file => file = if (fate == .half) .half else .new,
            .write_aside => new_file = if (fate == .half) .half else .new,
            .rename => file = new_file,
            .sync_file, .sync_aside, .sync_folder => {},
        }
    }
    return file;
}

/// Everything that may be found when the power ends after these requests.
fn findAll(steps: []const Step) std.EnumSet(Found) {
    var found: std.EnumSet(Found) = .empty;
    const fate_count = @typeInfo(Fate).@"enum".field_names.len;
    const combinations = std.math.pow(usize, fate_count, steps.len);
    for (0..combinations) |combination| {
        var fates: [most_steps]Fate = undefined;
        var rest = combination;
        for (fates[0..steps.len], 0..) |*fate, index| {
            fate.* = @fromBackingInt(@intCast(rest % fate_count));
            rest /= fate_count;
            if (isSafe(steps, index)) fate.* = .whole;
        }
        found.insert(replay(steps, fates[0..steps.len]));
    }
    return found;
}

/// The same, when the power may end at any moment of the way.
fn findAtAnyMoment(steps: []const Step) std.EnumSet(Found) {
    var found: std.EnumSet(Found) = .empty;
    for (0..steps.len + 1) |done| found.setUnion(findAll(steps[0..done]));
    return found;
}

/// The names of what was found, to show.
fn namesOf(set: std.EnumSet(Found), buffer: *[4]Found) []Found {
    var len: usize = 0;
    for (std.enums.values(Found)) |found| {
        if (!set.contains(found)) continue;
        buffer[len] = found;
        len += 1;
    }
    return buffer[0..len];
}

/// Exchanges the content of a file. Whoever reads it finds the old text or the
/// new one, and when this function returns, the new one is on the disk.
pub fn save(io: Io, folder: Io.Dir, name: []const u8, text: []const u8) !void {
    var file = try folder.createFileAtomic(io, name, .{ .replace = true });
    defer file.deinit(io);
    try file.file.writePositionalAll(io, text, 0);
    try file.file.sync(io);
    try file.replace(io);
    try syncFolder(io, folder);
}

/// The name of a file is kept by its folder, which also needs a sync.
fn syncFolder(io: Io, folder: Io.Dir) !void {
    const itself = try folder.openFile(io, ".", .{});
    defer itself.close(io);
    try itself.sync(io);
}

test "only the careful way is safe at any moment" {
    const safe: std.EnumSet(Found) = .initMany(&.{ .old, .new });
    try std.testing.expect(findAtAnyMoment(aside).eql(safe));
    try std.testing.expect(!findAtAnyMoment(over_the_old).eql(safe));
    try std.testing.expect(!findAtAnyMoment(aside_in_a_hurry).eql(safe));
}

test "after the end, only the new text" {
    try std.testing.expect(findAll(aside).eql(.initOne(.new)));
}

test "save changes the file" {
    const io = std.testing.io;
    var temporary = std.testing.tmpDir(.{});
    defer temporary.cleanup();
    var buffer: [16]u8 = undefined;
    for ([_][]const u8{ "one text", "another" }) |text| {
        try save(io, temporary.dir, "notes.txt", text);
        try std.testing.expectEqualStrings(
            text,
            try temporary.dir.readFile(io, "notes.txt", &buffer),
        );
    }
}

pub fn main() void {
    const ways = [_]struct { name: []const u8, steps: []const Step }{
        .{ .name = "over it", .steps = over_the_old },
        .{ .name = "beside it, in a hurry", .steps = aside_in_a_hurry },
        .{ .name = "beside it", .steps = aside },
    };
    for (ways) |way| {
        var buffer: [4]Found = undefined;
        std.debug.print("{s}:", .{way.name});
        for (namesOf(findAtAnyMoment(way.steps), &buffer)) |found| {
            std.debug.print(" {t}", .{found});
        }
        std.debug.print("\n", .{});
    }
}
