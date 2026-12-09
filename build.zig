//
// Adapted from https://ziglang.org/learn/build-system/#dynamic-library
//

const std = @import("std");
const zon = @import("build.zig.zon");

const release_targets = [_][]const u8{
    "x86_64-linux-gnu.2.17",
    "x86_64-linux-musl",
    "aarch64-linux-gnu.2.17",
    "aarch64-linux-musl",
};

pub fn build(b: *std.Build) void {
    const optimize = b.option(
        std.builtin.Optimize,
        "optimize",
        "Optimization mode",
    ) orelse .fast;

    const options = b.addOptions();
    options.addOption([]const u8, "version", "v" ++ zon.version);

    // Allow overriding the default release targets.
    const targets: []const []const u8 = if (b.option(
        []const u8,
        "target",
        "Build only the specified target",
    )) |target| &.{target} else &release_targets;

    const release_dir = "v" ++ zon.version;

    const staging = b.addWriteFiles();
    const checksums = b.addSystemCommand(&.{"sha256sum"});

    for (targets) |triple| {
        const target = b.resolveTargetQuery(
            std.Target.Query.parse(.{
                .arch_os_abi = triple,
                .cpu_features = "baseline",
            }) catch unreachable,
        );

        const printa = b.addLibrary(.{
            .name = "printa",
            .linkage = .dynamic,
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/printa.zig"),
                .target = target,
                .optimize = optimize,
                .link_libc = true,
                .pic = true,
            }),
        });
        printa.root_module.addOptions("build_options", options);

        const name = b.fmt("printa-{s}-{s}", .{ zon.version, triple });
        const artifact = staging.addCopyFile(printa.getEmittedBin(), name);

        const install = b.addInstallFile(
            artifact,
            b.fmt("{s}/{s}", .{ release_dir, name }),
        );

        b.getInstallStep().dependOn(&install.step);

        checksums.addArg(name);
        checksums.addFileInput(artifact);
    }
}

