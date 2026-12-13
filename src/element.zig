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
// This file contains element optimization for printing gameserver frames.
// The expected typical frame array contains cells with bg/fg ANSI sequences,
//   a character, and then an optional reset sequence.
// The method of printing these elements aims to optimize out redundant cell
//   bg/fg ANSI.
// If an element does not fit the expected template, the handling below prints
//   it as it comes, resetting state before moving to the next cell.
//

const std = @import("std");

const arr = @import("array.zig");

extern "c" var stdout: *std.c.FILE;

pub const ElementContext = struct {
    prevAnsi: []const u8 = "",
    prevReset: bool = false,
    printFail: bool = false,
    hasAnsi: bool = false,

    /// Print slice to stdout
    fn print(self: *ElementContext, value: []const u8) bool {
        if (self.printFail)
            return false;

        const written = std.c.fwrite(value.ptr, 1, value.len, stdout);
        self.printFail = written != value.len;

        return !self.printFail;
    }

    /// Emit ANSI reset sequence to stdout
    pub fn reset(self: *ElementContext) bool {
        return self.print("\x1b[0m");
    }
};

/// Print array elements, optimizing out redundant bg/fg ANSI escape sequences
pub fn printElement(ae: [*c]arr.ARRAY_ELEMENT, udata: ?*anyopaque) callconv(.c) c_int {
    // Get ElementContext from anyopaque
    const context: *ElementContext = @ptrCast(@alignCast(udata));

    // Get element value slice from ARRAY_ELEMENT
    const element: []const u8 = std.mem.span(arr.element_value(ae));
    if (element.len == 0)
        return 0;

    // Populate element slices as appropriate
    const cutReset = std.mem.cutSuffix(u8, element, "\x1b[0m");
    const value = cutReset orelse element;

    if (findBgFgAnsi(value)) |end| {
        // We've found a bg/fg ansi combo
        const ansi = value[0..end];
        const char = value[end..];

        // No more escapes should remain in expected cell format
        if (std.mem.findScalar(u8, char, 0x1b) == null) {
            const unchanged = std.mem.eql(u8, ansi, context.prevAnsi);
            const output = if (unchanged) char else value;

            // Print optimized output
            if (!context.print(output))
                return -1;

            // Set state appropriately
            context.prevAnsi = ansi;
            context.prevReset = cutReset != null;
            context.hasAnsi = true;

            return 0;
        }
    }

    // Print reset if previous cell ended with one
    if (context.prevReset) {
        if (!context.reset())
            return -1;
        context.prevAnsi = "";
    }

    // Print element
    if (!context.print(element))
        return -1;

    // Element could have unrecognized ANSI that disrupts prev state
    if (std.mem.findScalar(u8, element, 0x1b) != null) {
        context.prevAnsi = "";
        context.hasAnsi = true;
    }

    // Reset state
    context.prevReset = false;

    return 0;
}

/// Determine if slice includes a bg/fg ANSI escape at beginning
fn findBgFgAnsi(value: []const u8) ?usize {
    // Assert value starts with \x1b[48;2;
    if (!std.mem.startsWith(u8, value, "\x1b[48;2;"))
        return null;

    // Assert that m is in value
    const end = std.mem.findScalar(u8, value, 'm') orelse return null;

    // Assert end is within a reasonable range:
    //   shortest: ^[[48;2;x;x;x;38;2;x;x;xm
    //   longest:  ^[[48;2;xxx;xxx;xxx;38;2;xxx;xxx;xxxm
    if (end > 35 or end < 23)
        return null;

    // Assert that end is not the end of value
    if (value.len - 1 == end)
        return null;

    // Assert ;38;2; is in ansi slice of value[0..end]
    if (std.mem.find(u8, value[0..end], ";38;2;") == null)
        return null;

    // Good enough!
    return end + 1;
}

