//! What a sync costs. Run it with: zig run -O ReleaseFast bench.zig
const std = @import("std");

const Io = std.Io;

const amount = 200;
const line = "one line at the end of file\n";

pub fn main(init: std.process.Init) !void {
    std.debug.print("one sync per line:    {d} us\n", .{try append(init.io, 1)});
    std.debug.print("one sync every 50:    {d} us\n", .{try append(init.io, 50)});
    std.debug.print("no sync:              {d} us\n", .{try append(init.io, amount + 1)});
}

/// The time of each line, in microseconds, with one sync for each group.
fn append(io: Io, group: usize) !i64 {
    const name = "bench.tmp";
    const file = try Io.Dir.cwd().createFile(io, name, .{});
    defer Io.Dir.cwd().deleteFile(io, name) catch |err| std.log.warn("{t}", .{err});
    defer file.close(io);

    const start = Io.Clock.awake.now(io);
    for (0..amount) |index| {
        try file.writePositionalAll(io, line, index * line.len);
        if ((index + 1) % group == 0) try file.sync(io);
    }
    return @divTrunc(start.untilNow(io, .awake).toMicroseconds(), amount);
}
