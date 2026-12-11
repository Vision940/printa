//
// SPDX-License-Identifier: GPL-3.0-or-later
//
// /* Copyright (C) 1997-2023 Free Software Foundation, Inc.
//    Copyright (C) 2026 Daniel Tucker <github.com/Vision940>
//
//    This file is part of printa.
//    This file redefines components of GNU Bash, the Bourne Again SHell,
//    in Zig.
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
// Adapted from `zig translate-c` output
// Implements bash definitions for basic builtin functionality
//

// Bash Constants
pub const EXECUTION_SUCCESS: c_int = 0;
pub const EXECUTION_FAILURE: c_int = 1;

pub const EX_USAGE: c_int = 258;
pub const EX_BADUSAGE = 2;

pub const BUILTIN_ENABLED: c_int = 0x01;
pub const GETOPT_HELP: c_int = -99;

pub const sh_builtin_func_t = fn ([*c]WORD_LIST) callconv(.c) c_int;

// Bash Structs
pub const WORD_DESC = extern struct {
    word: [*c]u8,
    flags: c_int,
};

pub const WORD_LIST = extern struct {
    next: [*c]WORD_LIST,
    word: [*c]WORD_DESC,
};

pub const struct_builtin = extern struct {
    name: [*c]u8,
    function: ?*const sh_builtin_func_t,
    flags: c_int,
    long_doc: [*c]const [*c]u8,
    short_doc: [*c]const u8,
    handle: [*c]u8,
};

// Bash Functions
pub extern fn reset_internal_getopt() void;
pub extern fn internal_getopt([*c]WORD_LIST, [*c]u8) c_int;

pub extern fn builtin_help() void;
pub extern fn builtin_usage() void;
pub extern fn builtin_error([*c]const u8, ...) void;
pub extern fn builtin_warning([*c]const u8, ...) void;

pub extern fn shell_version_string() [*c]u8;
pub extern fn sh_chkwrite(c_int) c_int;

// Bash Variables
pub extern var loptend: [*c]WORD_LIST;

