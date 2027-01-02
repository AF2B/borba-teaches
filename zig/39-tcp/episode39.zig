//! TCP: a stream of bytes between two programs.
const std = @import("std");

const Io = std.Io;
const net = Io.net;

const longest_message = 1024;

/// A message on the wire: two bytes with the size, then the text.
fn send(writer: *Io.Writer, text: []const u8) (Io.Writer.Error || error{TooLong})!void {
    if (text.len > longest_message) return error.TooLong;
    try writer.writeInt(u16, @intCast(text.len), .big);
    try writer.writeAll(text);
    try writer.flush();
}

/// The next message, or null when the other side closed between messages. The
/// text is valid until the next read.
fn receive(reader: *Io.Reader) (Io.Reader.Error || error{TooLong})!?[]const u8 {
    const first = reader.takeByte() catch |err| switch (err) {
        error.EndOfStream => return null,
        error.ReadFailed => |failed| return failed,
    };
    const second = try reader.takeByte();
    const size = std.mem.readInt(u16, &.{ first, second }, .big);
    if (size > longest_message) return error.TooLong;
    return try reader.take(size);
}

/// Answers every message of a client in capital letters, until it closes.
fn serveClient(io: Io, stream: net.Stream) !void {
    defer stream.close(io);
    var in: [longest_message]u8 = undefined;
    var out: [longest_message]u8 = undefined;
    var reader = stream.reader(io, &in);
    var writer = stream.writer(io, &out);

    while (try receive(&reader.interface)) |text| {
        var answer: [longest_message]u8 = undefined;
        try send(&writer.interface, std.ascii.upperString(&answer, text));
    }
}

fn serveOne(io: Io, server: *net.Server) !void {
    try serveClient(io, try server.accept(io));
}

/// Starts a server, talks to it as a client, and stops it. Returns the answer.
fn talk(io: Io, text: []const u8, buffer: []u8) ![]u8 {
    const anywhere: net.IpAddress = .{ .ip4 = .loopback(0) };
    var server = try anywhere.listen(io, .{});
    defer server.deinit(io);
    var serving = try io.concurrent(serveOne, .{ io, &server });
    defer serving.cancel(io) catch |err| {
        std.log.warn("server: {t}", .{err});
    };

    const address = server.socket.address;
    const stream = try address.connect(io, .{ .mode = .stream });
    defer stream.close(io);
    var in: [longest_message]u8 = undefined;
    var out: [longest_message]u8 = undefined;
    var reader = stream.reader(io, &in);
    var writer = stream.writer(io, &out);

    try send(&writer.interface, text);
    const answer = try receive(&reader.interface) orelse return error.NoAnswer;
    if (answer.len > buffer.len) return error.TooLong;
    @memcpy(buffer[0..answer.len], answer);
    return buffer[0..answer.len];
}

test "messages arrive whole, however the bytes are cut" {
    var wire: [64]u8 = undefined;
    var writer: Io.Writer = .fixed(&wire);
    try send(&writer, "milk");
    try send(&writer, "");
    try send(&writer, "café");

    for (1..8) |piece| {
        var calls: [64]std.testing.Reader.Call = undefined;
        var amount: usize = 0;
        var pieces = std.mem.window(u8, writer.buffered(), piece, piece);
        while (pieces.next()) |bytes| : (amount += 1) calls[amount] = .{ .buffer = bytes };

        var buffer: [longest_message]u8 = undefined;
        var source: std.testing.Reader = .init(&buffer, calls[0..amount]);
        const reader = &source.interface;
        try std.testing.expectEqualStrings("milk", (try receive(reader)).?);
        try std.testing.expectEqualStrings("", (try receive(reader)).?);
        try std.testing.expectEqualStrings("café", (try receive(reader)).?);
        try std.testing.expectEqual(null, try receive(reader));
    }
}

pub fn main(init: std.process.Init) !void {
    var buffer: [longest_message]u8 = undefined;
    std.debug.print("{s}\n", .{try talk(init.io, "hello, server", &buffer)});
}
