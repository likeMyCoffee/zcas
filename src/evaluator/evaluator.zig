// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const btn = @import("types/builtins.zig");
const art = @import("eval/arithmetic.zig");

// Imported Types
const EvalContext = @import("../state/context.zig").EvalContext;
const Expr = @import("../ast/expr.zig").Expr;

pub const EvalError =
    std.mem.Allocator.Error ||
    std.Io.Writer.Error ||
    error{
        IntegerOverflow,
        IntegerUnderflow,
        DivideByZero,
        ExponentNotInteger,
        InvalidOperation,
        InvalidArgumentCount,
        NotYetImplemented,
        NotFound,
    };

pub fn eval(context: *EvalContext, allocator: std.mem.Allocator, expr: *const Expr) EvalError!Expr {
    return switch (expr.*) {
        .integer => |value| finalizeNumeric(context, .{ .integer = value }),

        .float => |value| finalizeNumeric(context, .{ .float = value }),

        .rational => |value| finalizeNumeric(context, .{ .rational = value }),

        .symbol => |name| {
            return btn.evalSymbol(context, allocator, name) catch |err| switch (err) {
                error.NotFound => .{ .symbol = name },
                else => err,
            };
        },

        .unary => |u| switch (u.op) {
            .negate => finalizeNumeric(
                context,
                try art.negate(allocator, try eval(context, allocator, u.expr)),
            ),
        },

        .binary => |b| blk: {
            const left = try eval(context, allocator, b.left);
            const right = try eval(context, allocator, b.right);

            break :blk switch (b.op) {
                .add => finalizeNumeric(context, try art.add(allocator, left, right)),
                .subtract => finalizeNumeric(context, try art.sub(allocator, left, right)),
                .multiply => finalizeNumeric(context, try art.mul(allocator, left, right)),
                .divide => finalizeNumeric(context, try art.div(allocator, left, right)),
                .power => finalizeNumeric(context, try art.pow(allocator, left, right)),
            };
        },

        .call => |call| blk: {
            // const evaluated_args = try allocator.alloc(*Expr, call.args.len);

            // for (call.args, 0..) |arg, i| {
            //     const evaluated = try eval(context, allocator, arg);
            //     const node = try allocator.create(Expr);
            //     node.* = evaluated;

            //     evaluated_args[i] = node;
            // }

            const call_expr = try btn.evalCall(context, allocator, call.name, call.args);

            if (std.mem.eql(u8, call.name, "exact")) break :blk call_expr;

            break :blk finalizeNumeric(
                context,
                call_expr,
            );
        },
    };
}

pub fn evalArgs(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    args: []*Expr,
) EvalError![]*Expr {
    const evaluated_args = try allocator.alloc(*Expr, args.len);

    for (args, 0..) |arg, i| {
        const evaluated = try eval(context, allocator, arg);
        const node = try allocator.create(Expr);
        node.* = evaluated;

        evaluated_args[i] = node;
    }

    return evaluated_args;
}

fn finalizeNumeric(context: *EvalContext, expr: Expr) Expr {
    if (context.numeric.mode != .approx) return expr;

    return switch (expr) {
        .rational => |r| .{
            .float = @as(f64, @floatFromInt(r.num)) /
                @as(f64, @floatFromInt(r.den)),
        },
        else => expr,
    };
}
