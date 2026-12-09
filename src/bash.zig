//
// Common utilities when interacting with bash
//

const std = @import("std");
const bltin = @import("builtin.zig");

const BashVersion = struct {
    major: u32,
    minor: u32,

    fn parse(version: []const u8) ?BashVersion {
        var parts = std.mem.splitScalar(u8, version, '.');

        return .{
            .major = std.fmt.parseInt(
                u32, parts.next() orelse return null, 10,
            ) catch return null,
            .minor = std.fmt.parseInt(
                u32, parts.next() orelse return null, 10,
            ) catch return null,
        };
    }

    fn atLeast(self: BashVersion, other: BashVersion) bool {
        return self.major > other.major or
            (self.major == other.major and self.minor >= other.minor);
    }
};

pub fn bashVersionRange(minimum: []const u8, maximum: []const u8) bool {
    const cur = BashVersion.parse(
        std.mem.span(bltin.shell_version_string()),
    ) orelse return false;

    const min = BashVersion.parse(minimum) orelse return false;
    const max = BashVersion.parse(maximum) orelse return false;

    return cur.atLeast(min) and max.atLeast(cur);
}

