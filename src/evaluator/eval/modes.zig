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

pub fn evalExact(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    var local = context.*;
    local.numeric.mode = .exact;

    return evl.eval(&local, allocator, args[0]);
}

pub fn evalApprox(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    function: BuiltinFunction,
    args: []*Expr,
) EvalError!Expr {
    _ = function;

    var local = context.*;
    local.numeric.mode = .approx;

    return evl.eval(&local, allocator, args[0]);
}
