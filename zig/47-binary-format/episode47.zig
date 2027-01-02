//! A binary format: each byte has its place, and a checksum watches them.
const std = @import("std");

const Io = std.Io;
const Crc = std.hash.crc.@"CRC-32/ISCSI";

const byte_order: std.builtin.Endian = .little;
const longest_key = 1 << 10;
const longest_value = 1 << 20;

pub const Record = struct {
    key: []const u8,
    value: []const u8,
};

/// The start of each record. It has its own checksum, because the sizes must be
/// right before anyone uses them.
pub const Header = struct {
    header_check: u32,
    body_check: u32,
    key_size: u16,
    value_size: u32,

    pub const size = 14;

    fn of(record: Record) error{TooLong}!Header {
        if (record.key.len > longest_key) return error.TooLong;
        if (record.value.len > longest_value) return error.TooLong;
        var body: Crc = .init();
        body.update(record.key);
        body.update(record.value);

        var header: Header = .{
            .header_check = 0,
            .body_check = body.final(),
            .key_size = @intCast(record.key.len),
            .value_size = @intCast(record.value.len),
        };
        header.header_check = Crc.hash(header.toBytes()[4..]);
        return header;
    }

    fn toBytes(self: Header) [size]u8 {
        var bytes: [size]u8 = undefined;
        std.mem.writeInt(u32, bytes[0..4], self.header_check, byte_order);
        std.mem.writeInt(u32, bytes[4..8], self.body_check, byte_order);
        std.mem.writeInt(u16, bytes[8..10], self.key_size, byte_order);
        std.mem.writeInt(u32, bytes[10..14], self.value_size, byte_order);
        return bytes;
    }

    fn fromBytes(bytes: *const [size]u8) Header {
        return .{
            .header_check = std.mem.readInt(u32, bytes[0..4], byte_order),
            .body_check = std.mem.readInt(u32, bytes[4..8], byte_order),
            .key_size = std.mem.readInt(u16, bytes[8..10], byte_order),
            .value_size = std.mem.readInt(u32, bytes[10..14], byte_order),
        };
    }
};

pub fn write(writer: *Io.Writer, record: Record) (Io.Writer.Error || error{TooLong})!void {
    const header: Header = try .of(record);
    try writer.writeAll(&header.toBytes());
    try writer.writeAll(record.key);
    try writer.writeAll(record.value);
}

/// What the start of some bytes has.
pub const Reading = union(enum) {
    /// A whole record, and where the next one starts.
    record: struct { record: Record, size: usize },
    /// The bytes ended before the record did.
    incomplete,
    /// The bytes changed after they were written.
    corrupted,
};

pub fn read(bytes: []const u8) Reading {
    if (bytes.len < Header.size) return .incomplete;
    const header: Header = .fromBytes(bytes[0..Header.size]);
    if (header.header_check != Crc.hash(bytes[4..Header.size])) return .corrupted;

    const size = Header.size + @as(usize, header.key_size) + header.value_size;
    if (bytes.len < size) return .incomplete;
    const body = bytes[Header.size..size];
    if (header.body_check != Crc.hash(body)) return .corrupted;
    return .{ .record = .{
        .record = .{ .key = body[0..header.key_size], .value = body[header.key_size..] },
        .size = size,
    } };
}

const example: Record = .{ .key = "lion", .value = "roar" };
const example_size = Header.size + example.key.len + example.value.len;

fn exampleBytes() (Io.Writer.Error || error{TooLong})![example_size]u8 {
    var bytes: [example_size]u8 = undefined;
    var writer: Io.Writer = .fixed(&bytes);
    try write(&writer, example);
    return bytes;
}

/// Changes each bit, one at a time. Returns how many changes went unseen.
fn countUnseenChanges() (Io.Writer.Error || error{TooLong})!u32 {
    const original = try exampleBytes();
    var unseen: u32 = 0;
    for (0..original.len * 8) |bit| {
        var bytes = original;
        bytes[bit / 8] ^= @as(u8, 1) << @intCast(bit % 8);
        if (read(&bytes) != .corrupted) unseen += 1;
    }
    return unseen;
}

/// A simple sum of the bytes. It does not see two bytes that exchange places.
fn weakSum(bytes: []const u8) u32 {
    var sum: u32 = 0;
    for (bytes) |byte| sum += byte;
    return sum;
}

test "every changed bit is seen" {
    try std.testing.expectEqual(0, try countUnseenChanges());
}

test "every cut is seen" {
    const bytes = try exampleBytes();
    for (0..bytes.len) |len| {
        try std.testing.expectEqual(Reading.incomplete, read(bytes[0..len]));
    }
}

fn checkRoundTrip(_: void, smith: *std.testing.Smith) anyerror!void {
    var key: [16]u8 = undefined;
    var value: [64]u8 = undefined;
    const record: Record = .{
        .key = key[0..smith.slice(&key)],
        .value = value[0..smith.slice(&value)],
    };
    var buffer: [128]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try write(&writer, record);
    const found = read(writer.buffered()).record;
    try std.testing.expectEqualDeep(record, found.record);
    try std.testing.expectEqual(writer.buffered().len, found.size);
}

test "what is written comes back" {
    try std.testing.fuzz({}, checkRoundTrip, .{});
}

pub fn main() !void {
    const bytes = try exampleBytes();
    std.debug.print("{x}\n", .{&bytes});
    std.debug.print("{s} says {s}\n", .{
        read(&bytes).record.record.key,
        read(&bytes).record.record.value,
    });
    std.debug.print("changes that got through: {d}\n", .{try countUnseenChanges()});
}
