//
// SPDX-License-Identifier: GPL-3.0-or-later
//
// /* Copyright (C) 2026 Daniel Tucker <github.com/Vision940>
//
//    This file is part of printa.
//
//    This program is free software: you can redistribute it and/or modify
//    it under the terms of the GNU General Public License as published by
//    the Free Software Foundation, either version 3 of the License, or
//    (at your option) any later version.
//
//    This program is distributed in the hope that it will be useful,
//    but WITHOUT ANY WARRANTY; without even the implied warranty of
//    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//    GNU General Public License for more details.
//
//    You should have received a copy of the GNU General Public License
//    along with this program. If not, see <http://www.gnu.org/licenses/>.
// */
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

