// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const Expr = @import("expr.zig").Expr;
const UnaryOp = @import("expr.zig").UnaryOp;
const BinaryOp = @import("expr.zig").BinaryOp;

pub fn int(value: i64) Expr {
    return .{ .integer = value };
}

pub fn float(value: f64) Expr {
    return .{ .float = value };
}

pub fn symbol(name: []const u8) Expr {
    return .{ .symbol = name };
}

pub fn node(allocator: std.mem.Allocator, expr: Expr) !*Expr {
    const out = try allocator.create(Expr);
    out.* = expr;
    return out;
}

pub fn negate(allocator: std.mem.Allocator, expr: Expr) !Expr {
    return .{
        .unary = .{
            .op = .negate,
            .expr = try node(allocator, expr),
        },
    };
}

pub fn unary(allocator: std.mem.Allocator, op: UnaryOp, expr: Expr) !Expr {
    return .{
        .unary = .{
            .op = op,
            .expr = try node(allocator, expr),
        },
    };
}

pub fn binary(allocator: std.mem.Allocator, op: BinaryOp, left: Expr, right: Expr) !Expr {
    return .{
        .binary = .{
            .op = op,
            .left = try node(allocator, left),
            .right = try node(allocator, right),
        },
    };
}

pub fn call1(
    allocator: std.mem.Allocator,
    name: []const u8,
    arg: Expr,
) !Expr {
    return call(allocator, name, &.{arg});
}

pub fn call(
    allocator: std.mem.Allocator,
    name: []const u8,
    args: []const Expr,
) !Expr {
    const local_args = try allocator.alloc(*Expr, args.len);

    for (args, 0..) |arg, i| {
        local_args[i] = try node(allocator, arg);
    }

    return .{
        .call = .{
            .name = name,
            .args = local_args,
        },
    };
}
