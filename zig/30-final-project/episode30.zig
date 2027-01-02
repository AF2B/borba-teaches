//! Reads the log of a server and reports how each path behaved.
const std = @import("std");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const default_path = "requests.log";
const max_log_size = 1024 * 1024;
const output_size = 4096;
const first_server_error = 500;

const usage_exit = 2;

const Method = enum { GET, POST, PUT, DELETE };

const Request = struct {
    method: Method,
    path: []const u8,
    status: u16,
    milliseconds: u32,
};

const ParseError = error{
    FieldMissing,
    FieldLeftOver,
    MethodUnknown,
    StatusInvalid,
    TimeInvalid,
};

/// One line of the log, understood or not.
const Line = union(enum) {
    request: Request,
    problem: struct { number: u32, reason: ParseError },
};

/// Reads one line, such as "GET / 200 12". The path points into the text.
fn parseRequest(text: []const u8) ParseError!Request {
    var fields = std.mem.tokenizeScalar(u8, text, ' ');

    const method = fields.next() orelse return error.FieldMissing;
    const path = fields.next() orelse return error.FieldMissing;
    const status = fields.next() orelse return error.FieldMissing;
    const time = fields.next() orelse return error.FieldMissing;
    if (fields.next() != null) return error.FieldLeftOver;

    return .{
        .method = std.meta.stringToEnum(Method, method) orelse return error.MethodUnknown,
        .path = path,
        .status = std.fmt.parseInt(u16, status, 10) catch return error.StatusInvalid,
        .milliseconds = std.fmt.parseInt(u32, time, 10) catch return error.TimeInvalid,
    };
}

/// Reads every line of a log. The caller frees the list, and the text must
/// live as long as it.
fn parseLog(allocator: Allocator, text: []const u8) Allocator.Error![]Line {
    var lines: std.ArrayList(Line) = .empty;
    errdefer lines.deinit(allocator);

    var number: u32 = 0;
    var pieces = std.mem.splitScalar(u8, text, '\n');
    while (pieces.next()) |piece| {
        number += 1;
        if (piece.len == 0) continue;

        try lines.append(allocator, if (parseRequest(piece)) |request|
            .{ .request = request }
        else |reason|
            .{ .problem = .{ .number = number, .reason = reason } });
    }
    return lines.toOwnedSlice(allocator);
}

/// What is known about one path.
const Summary = struct {
    path: []const u8,
    requests: u32 = 0,
    failures: u32 = 0,
    total_ms: u64 = 0,
    slowest_ms: u32 = 0,

    fn add(self: *Summary, request: Request) void {
        self.requests += 1;
        if (request.status >= first_server_error) self.failures += 1;
        self.total_ms += request.milliseconds;
        self.slowest_ms = @max(self.slowest_ms, request.milliseconds);
    }

    fn averageMs(self: Summary) u64 {
        std.debug.assert(self.requests > 0);
        return self.total_ms / self.requests;
    }

    /// The slowest path comes first. Equal ones follow the alphabet.
    fn isBefore(_: void, a: Summary, b: Summary) bool {
        if (a.slowest_ms != b.slowest_ms) return a.slowest_ms > b.slowest_ms;
        return std.mem.lessThan(u8, a.path, b.path);
    }
};

/// One summary for each path, in order. The caller frees the list.
fn summarize(allocator: Allocator, lines: []const Line) Allocator.Error![]Summary {
    var by_path: std.array_hash_map.String(Summary) = .empty;
    defer by_path.deinit(allocator);

    for (lines) |line| switch (line) {
        .request => |request| {
            const entry = try by_path.getOrPut(allocator, request.path);
            if (!entry.found_existing) entry.value_ptr.* = .{ .path = request.path };
            entry.value_ptr.add(request);
        },
        .problem => {},
    };

    const summaries = try allocator.dupe(Summary, by_path.values());
    std.mem.sort(Summary, summaries, {}, Summary.isBefore);
    return summaries;
}

fn writeReport(
    writer: *Io.Writer,
    summaries: []const Summary,
    lines: []const Line,
) Io.Writer.Error!void {
    try writer.print("{s:<10}{s:>8}{s:>8}{s:>8}{s:>8}\n", .{ "caminho", "pedidos", "falhas", "tempo", "pior" });
    for (summaries) |summary| {
        try writer.print("{s:<10}{d:>8}{d:>8}{d:>8}{d:>8}\n", .{
            summary.path,
            summary.requests,
            summary.failures,
            summary.averageMs(),
            summary.slowest_ms,
        });
    }
    for (lines) |line| switch (line) {
        .request => {},
        .problem => |problem| try writer.print("linha {d}: {t}\n", .{
            problem.number,
            problem.reason,
        }),
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const arguments = try init.minimal.args.toSlice(arena);
    const path = if (arguments.len > 1) arguments[1] else default_path;

    const text = Io.Dir.cwd().readFileAlloc(io, path, arena, .limited(max_log_size)) catch |err| {
        std.debug.print("não deu para ler {s}: {t}\n", .{ path, err });
        std.process.exit(usage_exit);
    };
    const lines = try parseLog(arena, text);
    const summaries = try summarize(arena, lines);

    var buffer: [output_size]u8 = undefined;
    var stdout: Io.File.Writer = .init(.stdout(), io, &buffer);
    try writeReport(&stdout.interface, summaries, lines);
    try stdout.interface.flush();
}

test "a good line becomes a request" {
    const request = try parseRequest("GET /search 200 340");
    try std.testing.expectEqualDeep(
        Request{ .method = .GET, .path = "/search", .status = 200, .milliseconds = 340 },
        request,
    );
}

test "each bad line has its reason" {
    const cases = [_]struct { []const u8, ParseError }{
        .{ "", error.FieldMissing },
        .{ "GET / 200", error.FieldMissing },
        .{ "GET / 200 12 x", error.FieldLeftOver },
        .{ "LOOK / 200 12", error.MethodUnknown },
        .{ "GET / ok 12", error.StatusInvalid },
        .{ "GET / 200 -1", error.TimeInvalid },
    };
    for (cases) |case| {
        const text, const reason = case;
        try std.testing.expectError(reason, parseRequest(text));
    }
}

test "summaries count every request and no problem" {
    const allocator = std.testing.allocator;

    const lines = try parseLog(allocator, "GET /a 200 10\nbad\nGET /a 500 30\nGET /b 200 20\n");
    defer allocator.free(lines);
    const summaries = try summarize(allocator, lines);
    defer allocator.free(summaries);

    try std.testing.expectEqualDeep(&[_]Summary{
        .{ .path = "/a", .requests = 2, .failures = 1, .total_ms = 40, .slowest_ms = 30 },
        .{ .path = "/b", .requests = 1, .total_ms = 20, .slowest_ms = 20 },
    }, summaries);
}

test "the report has a row for each path and a line for each problem" {
    const summaries = [_]Summary{.{ .path = "/a", .requests = 2, .total_ms = 40, .slowest_ms = 30 }};
    const lines = [_]Line{.{ .problem = .{ .number = 7, .reason = error.TimeInvalid } }};

    var buffer: [output_size]u8 = undefined;
    var writer: Io.Writer = .fixed(&buffer);
    try writeReport(&writer, &summaries, &lines);

    try std.testing.expectEqualStrings(
        \\caminho    pedidos  falhas   tempo    pior
        \\/a               2       0      20      30
        \\linha 7: TimeInvalid
        \\
    , writer.buffered());
}

fn checkMemory(allocator: Allocator) !void {
    const lines = try parseLog(allocator, "GET /a 200 1\nbad\nGET /b 200 2");
    defer allocator.free(lines);
    const summaries = try summarize(allocator, lines);
    defer allocator.free(summaries);
}

test "nothing leaks when memory runs out" {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkMemory, .{});
}
