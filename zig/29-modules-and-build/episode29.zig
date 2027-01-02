//! Modules and build: a program in more than one file.
const std = @import("std");
const Counter = @import("Counter.zig");
const temperature = @import("temperature.zig");

pub fn main() void {
    var counter: Counter = .{};

    for ([_]f64{ 0, 25, 100 }) |celsius| {
        std.debug.print("{d} °C = {d} °F\n", .{ celsius, temperature.toFahrenheit(celsius) });
        counter.add();
    }
    std.debug.print("conversions: {d}\n", .{counter.count});
}

test {
    _ = temperature;
}
