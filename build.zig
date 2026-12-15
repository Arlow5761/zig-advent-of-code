const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    inline for (1..2) |day| {
        const exe_name = std.fmt.comptimePrint("day{d:0>2}", .{day});
        const exe_root = std.fmt.comptimePrint("src/{d:0>2}/main.zig", .{day});
        const exe_run = std.fmt.comptimePrint("Run day {d}", .{day});

        const exe = b.addExecutable(.{
            .name = exe_name,
            .root_module = b.createModule(.{
                .root_source_file = b.path(exe_root),
                .target = target,
                .optimize = optimize,
            }),
        });

        b.installArtifact(exe);

        const run_step = b.step(exe_name, exe_run);
        const run_cmd = b.addRunArtifact(exe);
        run_step.dependOn(&run_cmd.step);
        run_cmd.step.dependOn(b.getInstallStep());
        run_cmd.addPassthruArgs();
    }
}
