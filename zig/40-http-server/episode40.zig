//! An HTTP server that attends many clients at the same time.
//! Run it with a port to keep it open: zig run episode40.zig -- 8080
const std = @import("std");

const Io = std.Io;
const http = std.http;
const net = Io.net;

const most_clients = 64;
const head_size = 4096;

/// How many times each word was counted. Many tasks use it together.
const Counters = struct {
    const Word = enum { cats, dogs };

    values: std.enums.EnumArray(Word, std.atomic.Value(u32)) = .initFill(.init(0)),

    fn add(self: *Counters, word: Word) u32 {
        return self.values.getPtr(word).fetchAdd(1, .monotonic) + 1;
    }

    fn get(self: *Counters, word: Word) u32 {
        return self.values.getPtr(word).load(.monotonic);
    }
};

const Answer = struct {
    status: http.Status,
    body: []const u8,
};

/// Decides what to answer. It knows nothing of the network.
fn route(
    counters: *Counters,
    method: http.Method,
    target: []const u8,
    buffer: []u8,
) Answer {
    if (std.mem.eql(u8, target, "/health")) {
        return .{ .status = .ok, .body = "ok\n" };
    }
    const prefix = "/count/";
    if (!std.mem.startsWith(u8, target, prefix)) return not_found;
    const word = std.meta.stringToEnum(Counters.Word, target[prefix.len..]) orelse
        return not_found;

    const value = switch (method) {
        .GET => counters.get(word),
        .POST => counters.add(word),
        else => return .{ .status = .method_not_allowed, .body = "use GET or POST\n" },
    };
    const body = std.fmt.bufPrint(buffer, "{d}\n", .{value}) catch |err| switch (err) {
        error.NoSpaceLeft => return .{ .status = .internal_server_error, .body = "" },
    };
    return .{ .status = .ok, .body = body };
}

const not_found: Answer = .{ .status = .not_found, .body = "not found\n" };

/// Answers the requests of one client until it closes the connection.
fn converse(io: Io, counters: *Counters, stream: net.Stream) anyerror!void {
    var in: [head_size]u8 = undefined;
    var out: [head_size]u8 = undefined;
    var reader = stream.reader(io, &in);
    var writer = stream.writer(io, &out);
    var server: http.Server = .init(&reader.interface, &writer.interface);

    while (true) {
        var request = server.receiveHead() catch |err| switch (err) {
            error.HttpConnectionClosing => return,
            else => |failed| return failed,
        };
        var buffer: [16]u8 = undefined;
        const answer = route(counters, request.head.method, request.head.target, &buffer);
        try request.respond(answer.body, .{ .status = answer.status });
        if (!request.head.keep_alive) return;
    }
}

/// A server of this computer, and what its tasks share.
const Service = struct {
    counters: Counters = .{},
    listener: net.Server,
    places: Io.Semaphore = .{ .permits = most_clients },
    patience: Io.Duration = .fromSeconds(5),

    const Visit = union(enum) {
        done: anyerror!void,
        late: Io.Cancelable!void,
    };

    /// Port zero asks for one that is free.
    fn init(io: Io, port: u16) !Service {
        const address: net.IpAddress = .{ .ip4 = .loopback(port) };
        return .{ .listener = try address.listen(io, .{ .reuse_address = true }) };
    }

    fn url(self: *const Service, path: []const u8, buffer: []u8) ![]u8 {
        const port = self.listener.socket.address.getPort();
        return std.fmt.bufPrint(buffer, "http://127.0.0.1:{d}{s}", .{ port, path });
    }

    /// Accepts clients until someone cancels it.
    fn run(self: *Service, io: Io) anyerror!void {
        var clients: Io.Group = .init;
        defer clients.cancel(io);

        while (true) {
            try self.places.wait(io);
            errdefer self.places.post(io);
            const stream = self.listener.accept(io) catch |err| switch (err) {
                error.ConnectionAborted => { // The client gave up in the line.
                    self.places.post(io);
                    continue;
                },
                else => |failed| return failed,
            };
            errdefer stream.close(io);
            try clients.concurrent(io, attend, .{ self, io, stream });
        }
    }

    /// Attends one client, for a limited time, and frees its place in the end.
    fn attend(self: *Service, io: Io, stream: net.Stream) Io.Cancelable!void {
        defer self.places.post(io);
        defer stream.close(io);
        self.converseInTime(io, stream) catch |err| switch (err) {
            error.Canceled => return error.Canceled,
            // A bad client is no reason to stop the server.
            else => |failed| std.log.info("client: {t}", .{failed}),
        };
    }

    fn converseInTime(self: *Service, io: Io, stream: net.Stream) anyerror!void {
        var places: [2]Visit = undefined;
        var race: Io.Select(Visit) = .init(io, &places);
        defer race.cancelDiscard();
        try race.concurrent(.done, converse, .{ io, &self.counters, stream });
        try race.concurrent(.late, Io.sleep, .{ io, self.patience, .awake });
        switch (try race.await()) {
            .done => |result| return result,
            .late => |slept| {
                try slept;
                return error.Timeout;
            },
        }
    }
};

const Serving = Io.Future(anyerror!void);

fn stop(serving: *Serving, io: Io) void {
    serving.cancel(io) catch |err| switch (err) {
        error.Canceled => {}, // It was the request.
        else => |failed| std.log.warn("server: {t}", .{failed}),
    };
}

/// Asks for a page and writes the status and the body.
fn ask(
    client: *http.Client,
    method: http.Method,
    url: []const u8,
    writer: *Io.Writer,
) !void {
    var buffer: [64]u8 = undefined;
    var body: Io.Writer = .fixed(&buffer);
    const result = try client.fetch(.{
        .location = .{ .url = url },
        .method = method,
        .payload = if (method == .POST) "" else null,
        .response_writer = &body,
    });
    try writer.print("{d} {s}", .{ @backingInt(result.status), body.buffered() });
}

/// Starts a server, asks for some pages, and stops it.
fn demonstrate(io: Io, allocator: std.mem.Allocator, writer: *Io.Writer) !void {
    var service: Service = try .init(io, 0);
    defer service.listener.deinit(io);
    var serving = try io.concurrent(Service.run, .{ &service, io });
    defer stop(&serving, io);

    var client: http.Client = .{ .allocator = allocator, .io = io };
    defer client.deinit();
    var address: [64]u8 = undefined;
    try ask(&client, .GET, try service.url("/health", &address), writer);
    try ask(&client, .POST, try service.url("/count/cats", &address), writer);
    try ask(&client, .POST, try service.url("/count/cats", &address), writer);
    try ask(&client, .GET, try service.url("/count/birds", &address), writer);
}

fn postOnce(io: Io, allocator: std.mem.Allocator, url: []const u8) anyerror!void {
    var client: http.Client = .{ .allocator = allocator, .io = io };
    defer client.deinit();
    const result = try client.fetch(.{ .location = .{ .url = url }, .payload = "" });
    if (result.status != .ok) return error.Refused;
}

test "forty clients at the same time, and no count is lost" {
    const io = std.testing.io;
    var service: Service = try .init(io, 0);
    defer service.listener.deinit(io);
    var serving = try io.concurrent(Service.run, .{ &service, io });
    defer stop(&serving, io);

    var address: [64]u8 = undefined;
    const url = try service.url("/count/cats", &address);
    var clients: [40]Io.Future(anyerror!void) = undefined;
    for (&clients) |*client| {
        client.* = io.async(postOnce, .{ io, std.testing.allocator, url });
    }
    // Every client is awaited before the first failure can leave the test.
    var results: [clients.len]anyerror!void = undefined;
    for (&clients, &results) |*client, *result| result.* = client.await(io);
    for (results) |result| try result;
    try std.testing.expectEqual(clients.len, service.counters.get(.cats));
}

test "a silent client does not keep its place" {
    const io = std.testing.io;
    var service: Service = try .init(io, 0);
    defer service.listener.deinit(io);
    service.patience = .fromMilliseconds(20);
    var serving = try io.concurrent(Service.run, .{ &service, io });
    defer stop(&serving, io);

    const stream = try service.listener.socket.address.connect(io, .{ .mode = .stream });
    defer stream.close(io);
    var buffer: [16]u8 = undefined;
    var reader = stream.reader(io, &buffer);
    try std.testing.expectError(error.EndOfStream, reader.interface.takeByte());
}

test "the decision needs no network" {
    var counters: Counters = .{};
    var buffer: [16]u8 = undefined;
    _ = route(&counters, .POST, "/count/dogs", &buffer);
    const answer = route(&counters, .GET, "/count/dogs", &buffer);
    try std.testing.expectEqualStrings("1\n", answer.body);

    const refused = route(&counters, .DELETE, "/count/dogs", &buffer);
    try std.testing.expectEqual(.method_not_allowed, refused.status);
}

pub fn main(init: std.process.Init) !void {
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    if (arguments.len > 1) {
        const port = try std.fmt.parseInt(u16, arguments[1], 10);
        var service: Service = try .init(init.io, port);
        defer service.listener.deinit(init.io);
        std.debug.print("http://127.0.0.1:{d}/health\n", .{port});
        return service.run(init.io);
    }

    var buffer: [256]u8 = undefined;
    var out = Io.File.stdout().writer(init.io, &buffer);
    try demonstrate(init.io, init.gpa, &out.interface);
    try out.interface.flush();
}
