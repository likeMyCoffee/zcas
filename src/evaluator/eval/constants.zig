// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const Expr = @import("../../ast/expr.zig").Expr;
const EvalContext = @import("../../state/context.zig").EvalContext;
const EvalError = @import("../evaluator.zig").EvalError;
const BuiltinFunction = @import("../types/builtins.zig").BuiltinFunction;
const BuiltinValue = @import("../types/builtins.zig").BuiltinValue;

pub fn evalPi(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    constant: BuiltinValue,
) EvalError!Expr {
    _ = allocator;

    switch (context.numeric.mode) {
        .exact => return .{ .symbol = constant.name },
        .approx => return .{ .float = std.math.pi },
    }
}

pub fn evalE(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    constant: BuiltinValue,
) EvalError!Expr {
    _ = allocator;

    switch (context.numeric.mode) {
        .exact => return .{ .symbol = constant.name },
        .approx => return .{ .float = std.math.e },
    }
}

pub fn evalTau(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    constant: BuiltinValue,
) EvalError!Expr {
    _ = allocator;

    switch (context.numeric.mode) {
        .exact => return .{ .symbol = constant.name },
        .approx => return .{ .float = std.math.tau },
    }
}
