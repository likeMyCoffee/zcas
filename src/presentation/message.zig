// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const Culture = @import("../state/context.zig").Culture;
const NumericMode = @import("../state/context.zig").NumericMode;
const AngleMode = @import("../state/context.zig").AngleMode;

pub const StringId = enum {
    exact,
    approximate,
    radians,
    degrees,
    gradians,
    numeric_mode,
    angle_mode,
};

pub const MessageId = enum {
    context_status,

    numeric_mode,
    angle_mode,
    numeric_mode_changed,
    angle_mode_changed,
    precision_changed,

    invalid_argument_count,
    unexpected_char,
    unexpected_token,

    integer_overflow,
    integer_underflow,
    divide_by_zero,
    exponent_not_integer,

    expected_expression,
    expected_closing_paren,

    unknown_command,
    unknown_function,

    arg_count,
    arg_count_min,

    help,
    usage_precision,
    usage_token,
    usage_ast,
    usage_eval,

    token_view,
    ast_view,
    eval_view,
};

pub fn string(culture: Culture, id: StringId) []const u8 {
    return switch (culture) {
        .en => switch (id) {
            .exact => "Exact",
            .approximate => "Approximate",
            .radians => "Radians",
            .degrees => "Degrees",
            .gradians => "Gradians",
            .numeric_mode => "Numeric Mode",
            .angle_mode => "Angle Mode",
        },
        // .nl => switch (id) {
        //},
    };
}

pub fn numericModeToString(mode: NumericMode) StringId {
    return switch (mode) {
        .exact => StringId.exact,
        .approx => StringId.approximate,
    };
}

pub fn angleModeToString(mode: AngleMode) StringId {
    return switch (mode) {
        .degrees => StringId.degrees,
        .radians => StringId.radians,
        .gradians => StringId.gradians,
    };
}

pub fn template(
    culture: Culture,
    id: MessageId,
) []const u8 {
    return switch (culture) {
        .en => switch (id) {
            .unknown_command => "unknown command: {s}  try :help",
            .unknown_function => "function '{s}' is not defined",

            .numeric_mode => "{s}",
            .angle_mode => "{s}",
            .numeric_mode_changed => "Numeric Mode: {s}",
            .angle_mode_changed => "Angle Mode: {s}",
            .precision_changed => "Precision: {d}",
            .context_status =>
            \\Numeric Mode : {s}
            \\Angle Mode   : {s}
            \\Precision    : {d}
            ,
            .invalid_argument_count => "expected {d} arguments got {d}",
            .unexpected_char => "unexpected character '{c}'",
            .unexpected_token => "unexpected token, expected '{s}' but found '{s}'",

            .integer_overflow => "integer overflow",
            .integer_underflow => "integer underflow",
            .divide_by_zero => "cannot divide by zero",
            .exponent_not_integer => "only integer exponents supported",

            .expected_expression => "expression is incomplete or invalid",
            .expected_closing_paren => "missing closing paren",

            .arg_count => "{s}() expected {d} argument, found {d}",
            .arg_count_min => "{s}() expects >={d} arguments, found {d}",

            .usage_precision => "usage: :precision <digits>",
            .usage_token => "usage: :tokens <expression>",
            .usage_ast => "usage: :ast <expression>",
            .usage_eval => "usage: :eval <expression>",
            .help =>
            \\[General Commands]
            \\  :help                 show this help page
            \\  :quit                 exit the calculator
            \\  :exit                 exit the calculator
            \\
            \\[Context Mode Commands]
            \\  :ctx                  show context modes
            \\  :exact                set mode to exact representation
            \\  :approx               set mode to approximate representation
            \\  :deg                  set mode to degrees representation
            \\  :rad                  set mode to approximate representation
            \\
            \\[Debug Commands]
            \\  :tokens <expression>  show lexer tokens
            \\  :ast <expression>     show parsed AST tree
            \\  :eval <expression>    show evaluation trace tree
            ,
            .token_view => unreachable, // Should get intercepted and sent for a view
            .ast_view => unreachable, // Should get intercepted and sent for a view
            .eval_view => unreachable, // Should get intercepted and sent for a view
        },
    };
}
