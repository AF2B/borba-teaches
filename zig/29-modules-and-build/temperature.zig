//! Changes between two scales of temperature.
const std = @import("std");

const freezing = 32.0;
const ratio = 9.0 / 5.0;

pub const Scale = enum { celsius, fahrenheit };

/// A temperature in Fahrenheit.
pub fn toFahrenheit(celsius: f64) f64 {
    return scaled(celsius) + freezing;
}

fn scaled(celsius: f64) f64 {
    return celsius * ratio;
}

test "water boils at 212" {
    try std.testing.expectApproxEqAbs(212.0, toFahrenheit(100.0), 0.001);
}
