//! A parser that gets faster in steps, and never changes its answer.
const std = @import("std");

const Allocator = std.mem.Allocator;
const Io = std.Io;

const separator = ';';
const line_end = '\n';

/// What is known about one city. Temperatures are in tenths of a degree.
pub const Stats = struct {
    lowest: i32 = std.math.maxInt(i32),
    highest: i32 = std.math.minInt(i32),
    sum: i64 = 0,
    count: u32 = 0,

    fn add(self: *Stats, tenths: i32) void {
        self.lowest = @min(self.lowest, tenths);
        self.highest = @max(self.highest, tenths);
        self.sum += tenths;
        self.count += 1;
    }

    fn merge(self: *Stats, other: Stats) void {
        self.lowest = @min(self.lowest, other.lowest);
        self.highest = @max(self.highest, other.highest);
        self.sum += other.sum;
        self.count += other.count;
    }
};

/// The names point into the text, which must live longer than the report.
pub const Report = std.array_hash_map.String(Stats);

pub const ReadError = Allocator.Error || error{ BadLine, BadNumber };

/// First version: the tools of the library, and nothing else.
pub fn readSimple(allocator: Allocator, text: []const u8) ReadError!Report {
    return readWith(allocator, text, tenthsByLibrary);
}

/// Second version: the same walk, with its own way to read numbers.
pub fn readDigits(allocator: Allocator, text: []const u8) ReadError!Report {
    return readWith(allocator, text, tenthsByHand);
}

fn readWith(
    allocator: Allocator,
    text: []const u8,
    comptime tenthsOf: fn (text: []const u8) error{BadNumber}!i32,
) ReadError!Report {
    var report: Report = .empty;
    errdefer report.deinit(allocator);

    var lines = std.mem.splitScalar(u8, text, line_end);
    while (lines.next()) |line| {
        if (line.len == 0) continue;
        const middle = std.mem.findScalar(u8, line, separator) orelse return error.BadLine;
        const entry = try report.getOrPut(allocator, line[0..middle]);
        if (!entry.found_existing) entry.value_ptr.* = .{};
        entry.value_ptr.add(try tenthsOf(line[middle + 1 ..]));
    }
    return report;
}

fn tenthsByLibrary(text: []const u8) error{BadNumber}!i32 {
    const degrees = std.fmt.parseFloat(f64, text) catch return error.BadNumber;
    // Written this way, it also refuses what is not a number.
    if (!(@abs(degrees) < 100)) return error.BadNumber;
    return @intFromFloat(@round(degrees * 10));
}

/// Reads only what the file promises: a sign, one or two digits, a point and
/// one digit.
fn tenthsByHand(text: []const u8) error{BadNumber}!i32 {
    const negative = text.len > 0 and text[0] == '-';
    const digits = if (negative) text[1..] else text;
    if (digits.len < 3 or digits.len > 4) return error.BadNumber;
    if (digits[digits.len - 2] != '.') return error.BadNumber;

    var tenths: i32 = try digitOf(digits[0]);
    if (digits.len == 4) tenths = tenths * 10 + try digitOf(digits[1]);
    tenths = tenths * 10 + try digitOf(digits[digits.len - 1]);
    return if (negative) -tenths else tenths;
}

fn digitOf(byte: u8) error{BadNumber}!i32 {
    return if (std.ascii.isDigit(byte)) byte - '0' else error.BadNumber;
}

/// Third version: reads the number without guessing its shape. Its size comes
/// out of the same calculation, so nobody looks for the end of the line.
pub fn readSteady(allocator: Allocator, text: []const u8) ReadError!Report {
    var report: Report = .empty;
    errdefer report.deinit(allocator);

    var place: usize = 0;
    while (place < text.len) {
        if (text[place] == line_end) {
            place += 1;
            continue;
        }
        const start = place;
        while (text[place] != separator) {
            place += 1;
            if (place == text.len or text[place] == line_end) return error.BadLine;
        }
        const city = text[start..place];
        const number = try numberAt(text[place + 1 ..]);
        place += 1 + number.size;
        if (place < text.len and text[place] != line_end) return error.BadNumber;

        const entry = try report.getOrPut(allocator, city);
        if (!entry.found_existing) entry.value_ptr.* = .{};
        entry.value_ptr.add(number.tenths);
    }
    return report;
}

const Number = struct { tenths: i32, size: usize };

/// The number in the beginning of a text. The sign and the amount of digits
/// become zeros and ones that enter the calculation, and not paths to choose.
fn numberAt(text: []const u8) error{BadNumber}!Number {
    const shortest = "0.0".len;
    if (text.len < shortest) return error.BadNumber;
    const minus: usize = @intFromBool(text[0] == '-');
    const two_digits: usize = @intFromBool(text[minus + 1] != '.');
    const size = minus + two_digits + shortest;
    if (text.len < size) return error.BadNumber;

    const tens = valueOf(text[minus]) * @as(i32, @intCast(two_digits));
    const units = valueOf(text[minus + two_digits]);
    const last = valueOf(text[size - 1]);
    const wrong = tens > 9 or units > 9 or last > 9 or text[size - 2] != '.';
    if (wrong) return error.BadNumber;

    const sign = 1 - 2 * @as(i32, @intCast(minus));
    return .{ .tenths = sign * (tens * 100 + units * 10 + last), .size = size };
}

/// The value of a digit. Any other byte gives more than nine.
fn valueOf(byte: u8) i32 {
    return byte -% '0';
}

const workers = 6;

/// Fourth version: one part of the text for each thread, and the reports merged.
pub fn readTogether(
    allocator: Allocator,
    io: Io,
    text: []const u8,
) (ReadError || Io.ConcurrentError)!Report {
    var tasks: [workers]?Io.Future(ReadError!Report) = @splat(null);
    defer for (&tasks) |*task| {
        if (task.*) |*running| {
            var part = running.cancel(io) catch continue;
            part.deinit(allocator);
        }
    };
    var from: usize = 0;
    for (&tasks, 1..) |*task, number| {
        const to = nextLine(text, text.len * number / workers);
        task.* = try io.concurrent(readSteady, .{ allocator, text[from..to] });
        from = to;
    }

    var report: Report = .empty;
    errdefer report.deinit(allocator);
    for (&tasks) |*task| {
        const part = try task.*.?.await(io);
        for (part.keys(), part.values()) |city, stats| {
            const entry = try report.getOrPut(allocator, city);
            if (!entry.found_existing) entry.value_ptr.* = .{};
            entry.value_ptr.merge(stats);
        }
    }
    return report;
}

/// Where the first line that starts at a place, or after it, begins.
fn nextLine(text: []const u8, place: usize) usize {
    if (place == 0 or place >= text.len) return @min(place, text.len);
    const end = std.mem.findScalarPos(u8, text, place - 1, line_end) orelse return text.len;
    return end + 1;
}

/// A file with made up temperatures. The caller frees it.
pub fn inventText(allocator: Allocator, lines: usize) Allocator.Error![]u8 {
    const cities = [_][]const u8{
        "recife",   "natal",      "belem",       "manaus",   "palmas",
        "curitiba", "santos",     "ouro preto",  "olinda",   "vitoria",
        "cuiaba",   "petropolis", "porto velho", "teresina", "aracaju",
        "goiania",  "londrina",   "boa vista",   "macapa",   "blumenau",
    };
    var source: std.Random.DefaultPrng = .init(42);
    const random = source.random();
    var text: std.ArrayList(u8) = .empty;
    errdefer text.deinit(allocator);
    for (0..lines) |_| {
        const city = cities[random.uintLessThan(usize, cities.len)];
        const tenths = random.intRangeAtMost(i32, -999, 999);
        const sign = if (tenths < 0) "-" else "";
        try text.print(allocator, "{s}{c}{s}{d}.{d}{c}", .{
            city, separator, sign, @abs(tenths) / 10, @abs(tenths) % 10, line_end,
        });
    }
    return text.toOwnedSlice(allocator);
}

fn showReport(report: Report, writer: *Io.Writer) Io.Writer.Error!void {
    for (report.keys(), report.values()) |city, stats| {
        const mean = @as(f64, @floatFromInt(stats.sum)) / @as(f64, @floatFromInt(stats.count));
        try writer.print("{s}: {d} readings, average {d:.1}\n", .{ city, stats.count, mean / 10 });
    }
}

test "both readers agree on every number that the file can have" {
    var buffer: [8]u8 = undefined;
    for (0..2000) |index| {
        const tenths = @as(i32, @intCast(index)) - 1000;
        if (tenths == -1000) continue;
        const sign = if (tenths < 0) "-" else "";
        const text = try std.fmt.bufPrint(&buffer, "{s}{d}.{d}", .{
            sign, @abs(tenths) / 10, @abs(tenths) % 10,
        });
        try std.testing.expectEqual(tenths, try tenthsByHand(text));
        try std.testing.expectEqual(tenths, try tenthsByLibrary(text));
    }
    for ([_][]const u8{ "", "-", "1", "1.", ".1", "1,2", "123.4", "1.23", "a.1", "--1.0" }) |text| {
        try std.testing.expectError(error.BadNumber, tenthsByHand(text));
    }
}

test "the four versions give the same report" {
    const gpa = std.testing.allocator;
    for ([_]usize{ 0, 1, 2, 5, 7, 1000 }) |lines| {
        const text = try inventText(gpa, lines);
        defer gpa.free(text);

        var simple = try readSimple(gpa, text);
        defer simple.deinit(gpa);
        var digits = try readDigits(gpa, text);
        defer digits.deinit(gpa);
        var steady = try readSteady(gpa, text);
        defer steady.deinit(gpa);
        var together = try readTogether(gpa, std.testing.io, text);
        defer together.deinit(gpa);

        for ([_]Report{ digits, steady, together }) |other| {
            try std.testing.expectEqual(simple.count(), other.count());
            for (simple.keys(), simple.values()) |city, stats| {
                try std.testing.expectEqual(stats, other.get(city));
            }
        }
    }
}

test "a bad line in any part stops everything" {
    const gpa = std.testing.allocator;
    const text = try inventText(gpa, 100);
    defer gpa.free(text);
    text[text.len - 2] = 'x';
    try std.testing.expectError(error.BadNumber, readTogether(gpa, std.testing.io, text));
}

test "the versions refuse the same lines" {
    const gpa = std.testing.allocator;
    const Case = struct { text: []const u8, err: ReadError };
    for ([_]Case{
        .{ .text = "natal", .err = error.BadLine },
        .{ .text = "natal\nrecife;1.0", .err = error.BadLine },
        .{ .text = "natal;", .err = error.BadNumber },
        .{ .text = "natal;-", .err = error.BadNumber },
        .{ .text = "natal;-1.", .err = error.BadNumber },
        .{ .text = "natal;1.0.\n", .err = error.BadNumber },
        .{ .text = "natal;123.4\n", .err = error.BadNumber },
        .{ .text = "natal;1,2\nnatal;1.0", .err = error.BadNumber },
    }) |case| {
        try std.testing.expectError(case.err, readDigits(gpa, case.text));
        try std.testing.expectError(case.err, readSteady(gpa, case.text));
    }
}

pub fn main(init: std.process.Init) !void {
    const text = "recife;27.4\nnatal;29.0\nrecife;25.1\nnatal;-1.5\n";
    var report = try readTogether(init.gpa, init.io, text);
    defer report.deinit(init.gpa);

    var buffer: [256]u8 = undefined;
    var out = Io.File.stdout().writer(init.io, &buffer);
    try showReport(report, &out.interface);
    try out.interface.flush();
}
