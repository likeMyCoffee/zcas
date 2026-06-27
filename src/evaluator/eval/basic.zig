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
const Rational = @import("../types/rational.zig").Rational;
const RationalError = @import("../types/rational.zig").RationalError;

pub fn evalAbs(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_arg = try evl.eval(context, allocator, args[0]);

    // All args are evaluated and error free
    return switch (eval_arg) {
        .integer => |i| .{ .integer = if (i < 0) -i else i },

        .float => |f| .{ .float = if (f < 0) -f else f },

        .rational => |v| .{ .rational = try Rational.init(@intCast(@abs(v.num)), v.den) },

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

        .symbol,
        .binary,
        .call,
        => {
            const new_args = try allocator.alloc(*Expr, 1);
            new_args[0] = try allocator.create(Expr);
            new_args[0].* = eval_arg;

            return .{ .call = .{ .name = function.name, .args = new_args } };
        },
    };
}

pub fn evalFloor(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_arg = try evl.eval(context, allocator, args[0]);

    return switch (eval_arg) {
        .integer => |i| .{ .integer = i },

        .float => |f| .{ .integer = @floor(f) },

        .rational => |v| {
            const q = @divTrunc(v.num, v.den);
            const r = @rem(v.num, v.den);
            if ((v.num < 0) and (r != 0)) return .{ .integer = q - 1 };
            return .{ .integer = q };
        },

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

        .symbol,
        .binary,
        .call,
        => {
            const new_args = try allocator.alloc(*Expr, 1);
            new_args[0] = try allocator.create(Expr);
            new_args[0].* = eval_arg;

            return .{ .call = .{ .name = function.name, .args = new_args } };
        },
    };
}

pub fn evalCeil(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    const eval_arg = try evl.eval(context, allocator, args[0]);

    return switch (eval_arg) {
        .integer => |i| .{ .integer = i },

        .float => |f| .{ .integer = @ceil(f) },

        .rational => |v| {
            const q = @divTrunc(v.num, v.den);
            const r = @rem(v.num, v.den);
            if ((v.num > 0) and (r != 0)) return .{ .integer = q + 1 };
            return .{ .integer = q };
        },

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

        .symbol,
        .binary,
        .call,
        => {
            const new_args = try allocator.alloc(*Expr, 1);
            new_args[0] = try allocator.create(Expr);
            new_args[0].* = eval_arg;

            return .{ .call = .{ .name = function.name, .args = new_args } };
        },
    };
}
