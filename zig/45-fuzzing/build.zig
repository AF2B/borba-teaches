const std = @import("std");

pub fn build(b: *std.Build) void {
    const test_step = b.step("test", "Run the tests");
    const broken_step = b.step("broken", "Run the tests of the broken reader");
    addTests(b, test_step, "episode45.zig");
    addTests(b, broken_step, "broken.zig");
}

fn addTests(b: *std.Build, step: *std.Build.Step, path: []const u8) void {
    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path(path),
            .target = b.graph.host,
        }),
        // The fuzzer needs marks in the code that only LLVM leaves.
        .use_llvm = true,
    });
    step.dependOn(&b.addRunArtifact(tests).step);
}
