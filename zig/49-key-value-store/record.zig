//! The record of episode 47, with one more case: a key that was removed.
const std = @import("std");

const Io = std.Io;
const Crc = std.hash.crc.@"CRC-32/ISCSI";

const byte_order: std.builtin.Endian = .little;
const longest_key = 1 << 10;
const longest_value = 1 << 20;
const header_size = 14;
/// In the place of the size of the value, says that the key was removed.
const removed_mark = std.math.maxInt(u32);

pub const largest = header_size + longest_key + longest_value;

pub const Record = struct {
    key: []const u8,
    /// Without a value, the record says that the key was removed.
    value: ?[]const u8,

    pub fn size(self: Record) usize {
        const value = self.value orelse "";
        return header_size + self.key.len + value.len;
    }
};

pub const WriteError = Io.Writer.Error || error{TooLong};

pub fn write(writer: *Io.Writer, record: Record) WriteError!void {
    const value = record.value orelse "";
    if (record.key.len > longest_key or value.len > longest_value) return error.TooLong;
    const value_size: u32 = if (record.value) |some| @intCast(some.len) else removed_mark;
    var body: Crc = .init();
    body.update(record.key);
    body.update(value);

    var header: [header_size]u8 = undefined;
    std.mem.writeInt(u32, header[4..8], body.final(), byte_order);
    std.mem.writeInt(u16, header[8..10], @intCast(record.key.len), byte_order);
    std.mem.writeInt(u32, header[10..14], value_size, byte_order);
    std.mem.writeInt(u32, header[0..4], Crc.hash(header[4..]), byte_order);

    try writer.writeAll(&header);
    try writer.writeAll(record.key);
    try writer.writeAll(value);
}

/// What the start of some bytes has.
pub const Reading = union(enum) {
    record: Record,
    /// The bytes ended before the record did.
    incomplete,
    /// The bytes changed after they were written.
    corrupted,
};

pub fn read(bytes: []const u8) Reading {
    if (bytes.len < header_size) return .incomplete;
    const header = bytes[0..header_size];
    const header_check = std.mem.readInt(u32, header[0..4], byte_order);
    if (header_check != Crc.hash(header[4..])) return .corrupted;

    const key_size = std.mem.readInt(u16, header[8..10], byte_order);
    const written_size = std.mem.readInt(u32, header[10..14], byte_order);
    const value_size = if (written_size == removed_mark) 0 else written_size;
    if (key_size > longest_key or value_size > longest_value) return .corrupted;

    const rest = bytes[header_size..];
    if (rest.len < key_size + value_size) return .incomplete;
    const body = rest[0 .. key_size + value_size];
    const body_check = std.mem.readInt(u32, header[4..8], byte_order);
    if (body_check != Crc.hash(body)) return .corrupted;
    return .{ .record = .{
        .key = body[0..key_size],
        .value = if (written_size == removed_mark) null else body[key_size..],
    } };
}
