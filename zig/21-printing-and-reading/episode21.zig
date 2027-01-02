//! Printing and reading: writers, readers and the buffer between them.
const std = @import("std");

const Io = std.Io;

const buffer_size = 1024;

const Temperature = struct {
    celsius: f64,

    /// How {f} shows a temperature.
    pub fn format(self: Temperature, writer: *Io.Writer) Io.Writer.Error!void {
        try writer.print("{d:.1} °C", .{self.celsius});
    }
};

/// Writes a small table. It does not know where the text goes.
fn writeTable(
    writer: *Io.Writer,
    names: []const []const u8,
    prices: []const u32,
) Io.Writer.Error!void {
    for (names, prices) |name, price| {
        try writer.print("{s:<8}|{d:>5}\n", .{ name, price });
    }
}

/// The sum of the numbers of a text, one per line. Skips what is not a number.
fn sumLines(reader: *Io.Reader) error{ ReadFailed, StreamTooLong }!u32 {
    var sum: u32 = 0;
    while (try reader.takeDelimiter('\n')) |line| {
        sum += std.fmt.parseInt(u32, line, 10) catch continue;
    }
    return sum;
}

pub fn main(init: std.process.Init) !void {
    var buffer: [buffer_size]u8 = undefined;
    var stdout: Io.File.Writer = .init(.stdout(), init.io, &buffer);
    const out = &stdout.interface;

    try writeTable(out, &.{ "pao", "leite" }, &.{ 2, 6 });
    try out.print("agora: {f}\n", .{Temperature{ .celsius = 21.46 }});

    var reader: Io.Reader = .fixed("10\n20\nx\n12");
    try out.print("soma: {d}\n", .{try sumLines(&reader)});

    try out.flush();
}
