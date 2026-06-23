// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const evl = @import("../evaluator.zig");
const basic = @import("../eval/basic.zig");
const trig = @import("../eval/trig.zig");
const constants = @import("../eval/constants.zig");
const modes = @import("../eval/modes.zig");

// Imported Types
const EvalContext = @import("../../state/context.zig").EvalContext;
const Expr = @import("../../ast/expr.zig").Expr;

const Builtin = union(enum) {
    value: BuiltinValue,
    function: BuiltinFunction,
};

pub const BuiltinValue = struct {
    name: []const u8,
    func: BuiltinValueEval,
};

pub const BuiltinFunction = struct {
    name: []const u8,
    arity: usize,
    func: BuiltinFunctionEval,
};

const BuiltinValueEval = *const fn (
    context: *EvalContext,
    allocator: std.mem.Allocator,
    self: BuiltinValue,
) evl.EvalError!Expr;

const BuiltinFunctionEval = *const fn (
    context: *EvalContext,
    allocator: std.mem.Allocator,
    self: BuiltinFunction,
    args: []*Expr,
) evl.EvalError!Expr;

const builtins = [_]Builtin{
    .{ .value = .{ .name = "pi", .func = constants.evalPi } },
    .{ .value = .{ .name = "e", .func = constants.evalE } },
    .{ .value = .{ .name = "tau", .func = constants.evalTau } },

    .{ .function = .{ .name = "exact", .arity = 1, .func = modes.evalExact } },
    .{ .function = .{ .name = "approx", .arity = 1, .func = modes.evalApprox } },

    .{ .function = .{ .name = "abs", .arity = 1, .func = basic.evalAbs } },

    .{ .function = .{ .name = "sin", .arity = 1, .func = trig.evalSin } },
    .{ .function = .{ .name = "cos", .arity = 1, .func = trig.evalCos } },
    .{ .function = .{ .name = "tan", .arity = 1, .func = trig.evalTan } },
};

pub fn evalSymbol(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    name: []const u8,
) evl.EvalError!Expr {
    for (builtins) |builtin| {
        switch (builtin) {
            .value => |constant| {
                if (std.mem.eql(u8, name, constant.name)) {
                    return constant.func(context, allocator, constant);
                }
            },
            .function => continue,
        }
    }

    return error.NotFound;
}

pub fn evalCall(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    name: []const u8,
    args: []*Expr,
) evl.EvalError!Expr {
    for (builtins) |builtin| {
        switch (builtin) {
            .value => continue,
            .function => |f| {
                if (std.mem.eql(u8, name, f.name)) {
                    if (args.len != f.arity) {
                        return evl.EvalError.InvalidArgumentCount;
                    }

                    return f.func(context, allocator, f, args);
                }
            },
        }
    }

    return evalUnknownCall(context, allocator, name, args);
}

fn evalUnknownCall(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    name: []const u8,
    args: []*Expr,
) evl.EvalError!Expr {
    _ = context;
    _ = allocator;
    _ = name;
    _ = args;
    return evl.EvalError.NotYetImplemented;
}
