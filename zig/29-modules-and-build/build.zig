const std = @import("std");

pub fn build(b: *std.Build) void {
    const module = b.createModule(.{
        .root_source_file = b.path("episode29.zig"),
        .target = b.standardTargetOptions(.{}),
        .optimize = b.standardOptimizeOption(.{}),
    });

    const program = b.addExecutable(.{ .name = "thermometer", .root_module = module });
    b.installArtifact(program);

    const run = b.addRunArtifact(program);
    b.step("run", "Run the program").dependOn(&run.step);

    const tests = b.addRunArtifact(b.addTest(.{ .root_module = module }));
    b.step("test", "Run the tests").dependOn(&tests.step);
}
