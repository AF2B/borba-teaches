//! Functions as values, and how to hide a type behind them.
const std = @import("std");

/// Uses a rule on each number, where it is.
fn applyAll(numbers: []i32, rule: *const fn (i32) i32) void {
    for (numbers) |*number| number.* = rule(number.*);
}

fn double(number: i32) i32 {
    return number * 2;
}

fn negate(number: i32) i32 {
    return -number;
}

/// Orders words from the shortest to the longest.
fn isShorter(_: void, a: []const u8, b: []const u8) bool {
    return a.len < b.len;
}

/// Something that knows how to keep a message.
const Logger = struct {
    context: *anyopaque,
    logFn: *const fn (context: *anyopaque, message: []const u8) void,

    fn log(self: Logger, message: []const u8) void {
        self.logFn(self.context, message);
    }
};

/// Counts the messages and forgets them.
const Counter = struct {
    count: u32 = 0,

    fn logger(self: *Counter) Logger {
        return .{ .context = self, .logFn = logFn };
    }

    fn logFn(context: *anyopaque, _: []const u8) void {
        const self: *Counter = @ptrCast(@alignCast(context));
        self.count += 1;
    }
};

/// Shows each message with a word in front of it.
const Prefixer = struct {
    prefix: []const u8,

    fn logger(self: *Prefixer) Logger {
        return .{ .context = self, .logFn = logFn };
    }

    fn logFn(context: *anyopaque, message: []const u8) void {
        const self: *Prefixer = @ptrCast(@alignCast(context));
        std.debug.print("{s}: {s}\n", .{ self.prefix, message });
    }
};

/// Works and tells a logger about it. It does not know which one.
fn work(logger: Logger) void {
    logger.log("started");
    logger.log("finished");
}

pub fn main() void {
    var numbers = [_]i32{ 1, 2, 3 };
    applyAll(&numbers, double);
    applyAll(&numbers, negate);
    std.debug.print("{any}\n", .{numbers});

    var words = [_][]const u8{ "avocado", "fig", "mango" };
    std.mem.sort([]const u8, &words, {}, isShorter);
    std.debug.print("shortest: {s}\n", .{words[0]});

    var counter: Counter = .{};
    work(counter.logger());
    std.debug.print("messages: {d}\n", .{counter.count});

    var prefixer: Prefixer = .{ .prefix = "app" };
    work(prefixer.logger());
}
