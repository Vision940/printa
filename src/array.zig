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
// Implements bash definitions for array copy functionality
//

// Bash Constants
pub const att_array: c_int = 0x0000004;
pub const att_local: c_int = 0x0000020;
pub const att_nameref: c_int = 0x0000800;
pub const att_special: c_int = 0x0010000;
pub const att_invisible: c_int = 0x0001000;

pub const ARRAY = opaque {};

pub const sh_var_value_func_t = fn ([*c]SHELL_VAR) callconv(.c) [*c]SHELL_VAR;
pub const sh_var_assign_func_t = fn ([*c]SHELL_VAR, [*c]u8, c_long, [*c]u8) callconv(.c) [*c]SHELL_VAR;
pub const sh_ae_map_func_t = fn ([*c]ARRAY_ELEMENT, ?*anyopaque) callconv(.c) c_int;

// Bash Structs
pub const ARRAY_ELEMENT = extern struct {
    ind: c_long = 0,
    value: [*c]u8 = null,
};

pub const SHELL_VAR = extern struct {
    name: [*c]u8 = null,
    value: [*c]u8 = null,
    exportstr: [*c]u8 = null,
    dynamic_value: ?*const sh_var_value_func_t = null,
    assign_func: ?*const sh_var_assign_func_t = null,
    attributes: c_int = 0,
    context: c_int = 0,
};

// Bash Functions
pub extern fn array_copy(*ARRAY) ?*ARRAY;
pub extern fn array_dispose(*ARRAY) void;
pub extern fn legal_identifier([*c]const u8) c_int;
pub extern fn find_variable([*c]const u8) ?*SHELL_VAR;
pub extern fn find_variable_noref([*c]const u8) ?*SHELL_VAR;
pub extern fn find_or_make_array_variable([*c]const u8, c_int) ?*SHELL_VAR;
pub extern fn array_walk(*ARRAY, ?*const sh_ae_map_func_t, ?*anyopaque) void;

// Bash Macros
pub inline fn array_cell(v: *const SHELL_VAR) ?*ARRAY {
    return @ptrCast(v.*.value);
}

pub inline fn array_p(v: *const SHELL_VAR) bool {
    return (v.*.attributes & att_array) != 0;
}

pub inline fn nameref_p(v: *const SHELL_VAR) bool {
    return (v.*.attributes & att_nameref) != 0;
}

pub inline fn element_value(ae: *const ARRAY_ELEMENT) [*c]const u8 {
    return ae.value;
}

