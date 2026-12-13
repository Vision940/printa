//! printa is a loadable bash builtin that quickly prints indexed arrays
//!
//! running `printa arr` after enabling the shared object
//!   will print all values of indexed array arr to screen
//
// This is largely an exercise in learning zig / bash loadable builtins
// However, it has an ulterior motive of speeding up printing to terminal
//   in the gameserver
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
// Want to make a bash builtin?
// Take a look at bash/examples/loadables/template.c
// This zig file was started from `zig translate-c template.c`
//

const std = @import("std");

const arr   = @import("array.zig");
const bash  = @import("bash.zig");
const bltin = @import("builtin.zig");
const el    = @import("element.zig");

const build_opts = @import("build_options");


fn printVersion() c_int {
    const version_text = std.fmt.comptimePrint(
        \\printa {s}
        \\Copyright (C) 2026 Daniel Tucker <github.com/Vision940>
        \\
        \\License GPL-3.0 or later
    , .{build_opts.version});

    const rc = std.c.printf("%s\n", version_text.ptr);
    return bltin.sh_chkwrite(
        if (rc < 0) bltin.EXECUTION_FAILURE
        else bltin.EXECUTION_SUCCESS,
    );
}

export fn printa_builtin(list: [*c]bltin.WORD_LIST) c_int {
    if (list != null) {
        const arg = std.mem.span(list.*.word.*.word);
        if (std.mem.eql(u8, arg, "--version")) {
            return printVersion();
        }
    }

    bltin.reset_internal_getopt();

    while (true) {
        switch (bltin.internal_getopt(list, @constCast("hv"))) {
            -1 => break,
            bltin.GETOPT_HELP, 'h' => {
                bltin.builtin_help();
                return bltin.EX_USAGE;
            },
            'v' => {
                return printVersion();
            },
            else => {
                bltin.builtin_usage();
                return bltin.EX_USAGE;
            },
        }
    }

    const args = bltin.loptend;
    var iter = args;
    var arg_count: usize = 0;

    while (iter != null) : (iter = iter.*.next)
        arg_count += 1;

    // Enforce 1 arg
    if (arg_count != 1) {
        bltin.builtin_usage();
        return bltin.EX_BADUSAGE;
    }

    const arr_name = args.*.word.*.word;

    // Using legal_identifier and not valid_identifier for compat
    if (arr.legal_identifier(arr_name) == 0) {
        bltin.builtin_error("%s: invalid variable name", arr_name);
        return bltin.EXECUTION_FAILURE;
    }

    // Find src array in env
    const src = arr.find_variable(arr_name) orelse {
        bltin.builtin_error("%s: variable not found", arr_name);
        return bltin.EXECUTION_FAILURE;
    };

    // Source array must be indexed array
    if (!arr.array_p(src)) {
        bltin.builtin_error("%s: not an indexed array", arr_name);
        return bltin.EXECUTION_FAILURE;
    }

    // Check flags on src array, don't care about readonly/namerefs
    if (src.*.dynamic_value != null or
        src.*.assign_func != null or
        (src.*.attributes & arr.att_special) != 0)
    {
        bltin.builtin_error("%s: unsupported source array", arr_name);
        return bltin.EXECUTION_FAILURE;
    }

    // array_cell macro is (ARRAY *)((var)->value) in bash/variables.h
    const src_arr = arr.array_cell(src) orelse
        return bltin.EXECUTION_FAILURE;

    // Set up element context
    var context: el.ElementContext = .{};

    // Print array with optimizing context
    arr.array_walk(src_arr, el.printElement, &context);

    // Print final ANSI reset after array
    if (context.hasAnsi)
        _ = context.reset();

    const rc = if (context.printFail) bltin.EXECUTION_FAILURE else bltin.EXECUTION_SUCCESS;
    return bltin.sh_chkwrite(rc);
}

export fn printa_builtin_load(_: [*c]u8) c_int {
    if (!bash.bashVersionRange("4.4", "5.3")) {
        bltin.builtin_error("incompatible bash version");
        return 0;
    }
    return 1;
}

export fn printa_builtin_unload(_: [*c]u8) void {}

export var printa_doc = [_][*c]u8{
    @constCast("Print an indexed array with ANSI optimization."),
    @constCast("    Prints all values of an indexed array in index order."),
    @constCast("    Values are printed without separators or a trailing newline."),
    @constCast("    Supports sparse arrays and namerefs."),
    @constCast(""),
    @constCast("    If the array elements contain ANSI bg/fg sequences, redundant"),
    @constCast("      sequences will be optimized out."),
    @constCast(""),
    @constCast("    Options:"),
    @constCast("      -h, --help       print help"),
    @constCast("      -v, --version    print printa version"),
    @constCast(""),
    @constCast("    Exit Status:"),
    @constCast("    Returns success unless an invalid option is supplied or an error occurs."),
    null,
};

export var printa_struct: bltin.struct_builtin = .{
    .name = @constCast("printa"),
    .function = printa_builtin,
    .flags = bltin.BUILTIN_ENABLED,
    .long_doc = &printa_doc,
    .short_doc = "printa [-hv] arr",
    .handle = null,
};

