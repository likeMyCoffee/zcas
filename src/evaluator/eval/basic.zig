// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const evl = @import("../evaluator.zig");

// Imported Types
const Expr = @import("../../ast/expr.zig").Expr;
const EvalContext = @import("../../state/context.zig").EvalContext;
const EvalError = @import("../evaluator.zig").EvalError;
const BuiltinFunction = @import("../types/builtins.zig").BuiltinFunction;

pub fn evalAbs(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_arg = try evl.eval(context, allocator, args[0]);

    return switch (eval_arg) {
        .integer => |i| .{ .integer = if (i < 0) -i else i },

        .float => |f| .{ .float = if (f < 0) -f else f },

        .unary => |u| switch (u.op) {
            .negate => blk: {
                const new_args = try allocator.alloc(*Expr, 1);
                new_args[0] = u.expr;

                break :blk .{
                    .call = .{
                        .name = function.name,
                        .args = new_args,
                    },
                };
            },
        },

        else => .{ .call = .{ .name = function.name, .args = args } },
    };
}
