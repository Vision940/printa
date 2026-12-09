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
    next: [*c]ARRAY_ELEMENT = null,
    prev: [*c]ARRAY_ELEMENT = null,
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

pub inline fn element_value(ae: *const ARRAY_ELEMENT) [*c]u8 {
    return @ptrCast(ae.*.value);
}

