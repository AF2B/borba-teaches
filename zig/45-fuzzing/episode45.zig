//! Fuzzing: a program that invents entries until another one breaks.
const std = @import("std");

const Io = std.Io;
const Smith = std.testing.Smith;

const mark = "NAME";
const longest_name = 20;

/// Writes a name after a mark and its size.
fn writeName(writer: *Io.Writer, name: []const u8) (Io.Writer.Error || error{TooLong})!void {
    if (name.len > longest_name) return error.TooLong;
    try writer.writeAll(mark);
    try writer.writeByte(@intCast(name.len));
    try writer.writeAll(name);
}

/// Reads a name that came from outside. It trusts nothing.
fn readName(bytes: []const u8) error{Invalid}![]const u8 {
    const head = mark.len + 1;
    if (bytes.len < head) return error.Invalid;
    if (!std.mem.startsWith(u8, bytes, mark)) return error.Invalid;
    const size = bytes[mark.len];
    if (size > longest_name or size != bytes.len - head) return error.Invalid;
    return bytes[head..];
}

const Guess = [mark.len]u8;

/// How many letters are right from the start. A real fuzzer sees something
/// alike: which parts of the program each entry reached.
fn progress(guess: Guess) usize {
    for (guess, mark, 0..) |letter, right, index| {
        if (letter != right) return index;
    }
    return mark.len;
}

/// Tries whole words at random. Returns how many tries it took.
fn guessBlindly(random: std.Random, limit: u32) ?u32 {
    for (1..limit + 1) |attempt| {
        const guess: Guess = @bitCast(random.int(u32));
        if (progress(guess) == mark.len) return @intCast(attempt);
    }
    return null;
}

/// Changes one letter of the best word so far, and keeps what went further.
fn guessWatching(random: std.Random, limit: u32) ?u32 {
    var best: Guess = @splat(0);
    for (1..limit + 1) |attempt| {
        var guess = best;
        guess[random.uintLessThan(usize, guess.len)] = random.int(u8);
        if (progress(guess) > progress(best)) best = guess;
        if (progress(best) == mark.len) return @intCast(attempt);
    }
    return null;
}

/// What is written comes back the same.
fn checkRoundTrip(_: void, smith: *Smith) anyerror!void {
    var name_buffer: [longest_name]u8 = undefined;
    const name = name_buffer[0..smith.slice(&name_buffer)];

    var buffer: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try writeName(&writer, name);
    try std.testing.expectEqualStrings(name, try readName(writer.buffered()));
}

/// Any bytes give a name or an error. And there is only one way to write a name.
fn checkAnyBytes(_: void, smith: *Smith) anyerror!void {
    var bytes_buffer: [32]u8 = undefined;
    const bytes = bytes_buffer[0..smith.slice(&bytes_buffer)];
    const name = readName(bytes) catch |err| switch (err) {
        error.Invalid => return,
    };

    var buffer: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try writeName(&writer, name);
    try std.testing.expectEqualStrings(bytes, writer.buffered());
}

test "what is written comes back" {
    try std.testing.fuzz({}, checkRoundTrip, .{});
}

test "any bytes give a name or an error" {
    try std.testing.fuzz({}, checkAnyBytes, .{});
}

test "entries that were a problem one day" {
    for ([_][]const u8{ "", "NAME", "NAME\x05ana", "NAME\xffana", "NAME\x01ana" }) |bytes| {
        try std.testing.expectError(error.Invalid, readName(bytes));
    }
}

pub fn main() void {
    var source: std.Random.DefaultPrng = .init(42);
    std.debug.print("às cegas, um milhão de vezes: {?d}\n", .{
        guessBlindly(source.random(), 1_000_000),
    });
    std.debug.print("olhando o progresso: {?d}\n", .{guessWatching(source.random(), 1_000_000)});
}
