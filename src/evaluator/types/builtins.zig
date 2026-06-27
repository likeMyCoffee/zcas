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
    arity: Arity,
    func: BuiltinFunctionEval,
};

pub const Arity = union(enum) {
    exact: usize,
    variadic: usize, // minimum args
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

    .{ .function = .{ .name = "exact", .arity = .{ .exact = 1 }, .func = modes.evalExact } },
    .{ .function = .{ .name = "approx", .arity = .{ .exact = 1 }, .func = modes.evalApprox } },

    .{ .function = .{ .name = "abs", .arity = .{ .exact = 1 }, .func = basic.evalAbs } },
    .{ .function = .{ .name = "floor", .arity = .{ .exact = 1 }, .func = basic.evalFloor } },
    .{ .function = .{ .name = "ceil", .arity = .{ .exact = 1 }, .func = basic.evalCeil } },

    .{ .function = .{ .name = "sin", .arity = .{ .exact = 1 }, .func = trig.evalSin } },
    .{ .function = .{ .name = "cos", .arity = .{ .exact = 1 }, .func = trig.evalCos } },
    .{ .function = .{ .name = "tan", .arity = .{ .exact = 1 }, .func = trig.evalTan } },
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
                    try checkArity(context, f, args.len);
                    return f.func(context, allocator, f, args);
                }
            },
        }
    }

    return evalUnknownCall(context, allocator, name, args);
}

fn checkArity(context: *EvalContext, function: BuiltinFunction, actual: usize) evl.EvalError!void {
    switch (function.arity) {
        .exact => |expected| {
            if (actual != expected) {
                try context.session.ledger.reportInvalidArgumentCount(
                    function.name,
                    expected,
                    actual,
                );
                return evl.EvalError.InvalidArgumentCount;
            }
        },
        .variadic => |min| {
            if (actual < min) {
                try context.session.ledger.reportInvalidArgumentCountMin(
                    function.name,
                    min,
                    actual,
                );
                return evl.EvalError.InvalidArgumentCount;
            }
        },
    }
}

fn evalUnknownCall(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    name: []const u8,
    args: []*Expr,
) evl.EvalError!Expr {
    _ = allocator;
    _ = args;
    try context.session.ledger.reportUnknownFunction(
        name,
    );
    return evl.EvalError.UnknownFunction;
}
