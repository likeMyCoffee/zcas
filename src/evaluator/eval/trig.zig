// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const make = @import("../../ast/expr_builder.zig");
const evl = @import("../evaluator.zig"); // TODO: Calls eval?!?

// Imported Types
const BuiltinFunction = @import("../types/builtins.zig").BuiltinFunction;
const EvalContext = @import("../../state/context.zig").EvalContext;
const Expr = @import("../../ast/expr.zig").Expr;
const EvalError = @import("../evaluator.zig").EvalError;

pub fn evalSin(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_args = try evl.evalArgs(context, allocator, args);

    return switch (context.numeric.mode) {
        .exact => evalSinExact(context, allocator, function, eval_args),
        .approx => evalSinApprox(context, allocator, function, eval_args),
    };
}

pub fn evalCos(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_args = try evl.evalArgs(context, allocator, args);

    return switch (context.numeric.mode) {
        .exact => evalCosExact(context, allocator, function, eval_args),
        .approx => evalCosApprox(context, allocator, function, eval_args),
    };
}

pub fn evalTan(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_args = try evl.evalArgs(context, allocator, args);

    return switch (context.numeric.mode) {
        .exact => evalTanExact(context, allocator, function, eval_args),
        .approx => evalTanApprox(context, allocator, function, eval_args),
    };
}

fn angleToRadians(context: *const EvalContext, value: f64) f64 {
    return switch (context.angle.mode) {
        .radians => value,
        .degrees => std.math.degreesToRadians(value),
        .gradians => value * std.math.pi / 200.0,
    };
}

fn evalSinExact(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    var local = context.*;

    return switch (args[0].*) {
        .integer => |value| {
            if (value == 0) {
                return make.int(0);
            } else if (value < 0) {
                const positive = std.math.negate(value) catch {
                    try context.session.ledger.reportIntegerOverflow();
                    return EvalError.IntegerOverflow;
                };

                return try make.negate(allocator, try make.call1(
                    allocator,
                    "sin",
                    make.int(positive),
                ));
            } else {
                return try make.call1(
                    allocator,
                    "sin",
                    args[0].*,
                );
            }
        },

        .float => |value| {
            if (value == 0) {
                return make.int(0);
            } else if (value < 0) {
                return try make.negate(allocator, try make.call1(
                    allocator,
                    "sin",
                    make.float(-value),
                ));
            } else {
                return try make.call1(
                    allocator,
                    "sin",
                    args[0].*,
                );
            }
        },

        .symbol => |symbol| {
            if (std.mem.eql(u8, symbol, "pi")) {
                return make.int(0);
            }

            return try make.call1(
                allocator,
                "sin",
                args[0].*,
            );
        },

        .unary => |u| {
            if (u.op == .negate) {
                const expr = try make.call1(allocator, "sin", u.expr.*);
                const result = try evl.eval(&local, allocator, &expr);

                const neg_expr = try make.negate(
                    allocator,
                    result,
                );

                return try evl.eval(&local, allocator, &neg_expr);
            }

            return try make.call1(allocator, "sin", args[0].*);
        },

        .rational,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "sin",
            args[0].*,
        ),
    };
}

fn evalSinApprox(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    return switch (args[0].*) {
        .integer => |value| {
            const f_value: f64 = @floatFromInt(value);
            const radians = angleToRadians(context, f_value);
            return make.float(std.math.sin(radians));
        },

        .float => |value| {
            const radians = angleToRadians(context, value);
            return make.float(std.math.sin(radians));
        },

        .symbol,
        .rational,
        .unary,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "sin",
            args[0].*,
        ),
    };
}

fn evalCosExact(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    var local = context.*;

    return switch (args[0].*) {
        .integer => |value| {
            if (value == 0) {
                return make.int(1);
            } else if (value < 0) {
                const positive = std.math.negate(value) catch {
                    try context.session.ledger.reportIntegerOverflow();
                    return EvalError.IntegerOverflow;
                };

                return try make.call1(
                    allocator,
                    "cos",
                    make.int(positive),
                );
            } else {
                return try make.call1(
                    allocator,
                    "cos",
                    make.int(value),
                );
            }
        },

        .float => |value| {
            if (value == 0) {
                return make.int(1);
            } else if (value < 0) {
                return try make.call1(
                    allocator,
                    "cos",
                    make.float(-value),
                );
            } else {
                return try make.call1(
                    allocator,
                    "cos",
                    args[0].*,
                );
            }
        },

        .symbol => |symbol| {
            if (std.mem.eql(u8, symbol, "pi")) {
                return make.int(-1);
                // or: return try make.negate(allocator, make.int(1));
            }

            return try make.call1(allocator, "cos", args[0].*);
        },

        .unary => |u| {
            if (u.op == .negate) {
                const expr = try make.call1(allocator, "cos", u.expr.*);
                const result = try evl.eval(&local, allocator, &expr);

                return try evl.eval(&local, allocator, &result);
            }

            return try make.call1(allocator, "cos", args[0].*);
        },

        .rational,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "cos",
            args[0].*,
        ),
    };
}

fn evalCosApprox(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    return switch (args[0].*) {
        .integer => |value| {
            const f_value: f64 = @floatFromInt(value);
            const radians = angleToRadians(context, f_value);
            return make.float(std.math.cos(radians));
        },

        .float => |value| {
            const radians = angleToRadians(context, value);
            return make.float(std.math.cos(radians));
        },

        .symbol,
        .rational,
        .unary,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "cos",
            args[0].*,
        ),
    };
}

fn evalTanExact(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    var local = context.*;

    return switch (args[0].*) {
        .integer => |value| {
            if (value == 0) {
                return make.int(0);
            } else if (value < 0) {
                const positive = std.math.negate(value) catch {
                    try context.session.ledger.reportIntegerOverflow();
                    return EvalError.IntegerOverflow;
                };

                return try make.negate(allocator, try make.call1(
                    allocator,
                    "tan",
                    make.int(positive),
                ));
            } else {
                return try make.call1(
                    allocator,
                    "tan",
                    args[0].*,
                );
            }
        },

        .float => |value| {
            if (value == 0) {
                return make.int(0);
            } else if (value < 0) {
                return try make.negate(allocator, try make.call1(
                    allocator,
                    "tan",
                    make.float(-value),
                ));
            } else {
                return try make.call1(
                    allocator,
                    "tan",
                    args[0].*,
                );
            }
        },

        .symbol => |symbol| {
            if (std.mem.eql(u8, symbol, "pi")) {
                return make.int(0);
            }

            return try make.call1(
                allocator,
                "tan",
                args[0].*,
            );
        },

        .unary => |u| {
            if (u.op == .negate) {
                const expr = try make.call1(allocator, "tan", u.expr.*);
                const result = try evl.eval(&local, allocator, &expr);

                const neg_expr = try make.negate(
                    allocator,
                    result,
                );

                return try evl.eval(&local, allocator, &neg_expr);
            }

            return try make.call1(allocator, "tan", args[0].*);
        },

        .rational,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "tan",
            args[0].*,
        ),
    };
}

fn evalTanApprox(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    return switch (args[0].*) {
        .integer => |value| {
            const f_value: f64 = @floatFromInt(value);
            const radians = angleToRadians(context, f_value);
            return make.float(std.math.tan(radians));
        },

        .float => |value| {
            const radians = angleToRadians(context, value);
            return make.float(std.math.tan(radians));
        },

        .symbol,
        .rational,
        .unary,
        .binary,
        .call,
        => return try make.call1(
            allocator,
            "tan",
            args[0].*,
        ),
    };
}
