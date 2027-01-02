//! Two tests that fail on purpose.
const std = @import("std");

test "a wrong answer" {
    try std.testing.expectEqual(5, 2 + 2);
}

test "a forgotten free" {
    const copy = try std.testing.allocator.dupe(u8, "home");
    try std.testing.expectEqualStrings("home", copy);
}
