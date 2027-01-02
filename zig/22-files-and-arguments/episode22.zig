//! Files and arguments: what comes from outside the program.
const std = @import("std");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const max_note_size = 64 * 1024;
const line_size = 256;
const path = "notes.txt";

/// Saves a text in a file. An old file is replaced.
fn save(io: Io, text: []const u8) !void {
    try Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = text });
}

/// Reads a whole file. The caller frees the text.
fn load(io: Io, allocator: Allocator, name: []const u8) ![]u8 {
    return Io.Dir.cwd().readFileAlloc(io, name, allocator, .limited(max_note_size));
}

/// How many lines a file has, without keeping it in memory.
fn countLines(io: Io, name: []const u8) !u32 {
    const file = try Io.Dir.cwd().openFile(io, name, .{});
    defer file.close(io);

    var buffer: [line_size]u8 = undefined;
    var reader = file.reader(io, &buffer);

    var lines: u32 = 0;
    while (try reader.interface.takeDelimiter('\n')) |_| lines += 1;
    return lines;
}

/// Writes many lines, a few at a time.
fn writeMany(io: Io, name: []const u8, amount: u32) !void {
    const file = try Io.Dir.cwd().createFile(io, name, .{});
    defer file.close(io);

    var buffer: [line_size]u8 = undefined;
    var writer = file.writer(io, &buffer);
    for (1..amount + 1) |number| {
        try writer.interface.print("linha {d}\n", .{number});
    }
    try writer.interface.flush();
}

/// The text of a file, or another text when there is no such file.
/// The caller frees it.
fn loadOr(io: Io, allocator: Allocator, name: []const u8, other: []const u8) ![]u8 {
    return load(io, allocator, name) catch |err| switch (err) {
        error.FileNotFound => allocator.dupe(u8, other),
        else => |unexpected| unexpected,
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const arguments = try init.minimal.args.toSlice(arena);
    const text = if (arguments.len > 1) arguments[1] else "leite\npão";

    try save(io, text);
    std.debug.print("salvo:\n{s}\n", .{try load(io, arena, path)});
    std.debug.print("linhas: {d}\n", .{try countLines(io, path)});
    try Io.Dir.cwd().deleteFile(io, path);

    const other = try loadOr(io, arena, "missing.txt", "vazio");
    std.debug.print("sem arquivo: {s}\n", .{other});
}
