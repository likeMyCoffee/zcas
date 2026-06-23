// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const EvalError = @import("../evaluator.zig").EvalError;
const BinaryOp = @import("../../ast/expr.zig").BinaryOp;
const Expr = @import("../../ast/expr.zig").Expr;
const Rational = @import("../../evaluator/types/rational.zig").Rational;

pub fn asRational(self: Expr) EvalError!Rational {
    return switch (self) {
        .integer => |x| Rational.fromInt(x),
        .rational => |r| r,
        else => error.InvalidOperation,
    };
}

pub fn fromRational(r: Rational) Expr {
    if (r.den == 1) return .{ .integer = r.num };
    return .{ .rational = r };
}

pub fn add(allocator: std.mem.Allocator, a: Expr, b: Expr) EvalError!Expr {
    switch (a) {
        .integer => |ai| switch (b) {
            .integer => |bi| return .{ .integer = ai + bi },
            .float => |bf| return .{ .float = @as(f64, @floatFromInt(ai)) + bf },
            else => {},
        },

        .float => |af| switch (b) {
            .integer => |bi| return .{ .float = af + @as(f64, @floatFromInt(bi)) },
            .float => |bf| return .{ .float = af + bf },
            else => {},
        },

        else => {},
    }

    const ar = asRational(a) catch null;
    const br = asRational(b) catch null;

    if (ar != null and br != null) {
        return fromRational(try ar.?.add(br.?));
    }

    return makeBinary(allocator, .add, a, b);
}

pub fn sub(allocator: std.mem.Allocator, a: Expr, b: Expr) EvalError!Expr {
    switch (a) {
        .integer => |ai| switch (b) {
            .integer => |bi| return .{ .integer = ai - bi },
            .float => |bf| return .{ .float = @as(f64, @floatFromInt(ai)) - bf },
            else => {},
        },

        .float => |af| switch (b) {
            .integer => |bi| return .{ .float = af - @as(f64, @floatFromInt(bi)) },
            .float => |bf| return .{ .float = af - bf },
            else => {},
        },

        else => {},
    }

    const ar = asRational(a) catch null;
    const br = asRational(b) catch null;

    if (ar != null and br != null) {
        return fromRational(try ar.?.sub(br.?));
    }

    return makeBinary(allocator, .subtract, a, b);
}

pub fn mul(allocator: std.mem.Allocator, a: Expr, b: Expr) EvalError!Expr {
    if (isZero(a)) return .{ .integer = 0 };
    if (isZero(b)) return .{ .integer = 0 };

    if (isOne(a)) return b;
    if (isOne(b)) return a;

    switch (a) {
        .integer => |ai| switch (b) {
            .integer => |bi| return .{ .integer = ai * bi },
            .float => |bf| return .{ .float = @as(f64, @floatFromInt(ai)) * bf },
            else => {},
        },

        .float => |af| switch (b) {
            .integer => |bi| return .{ .float = af * @as(f64, @floatFromInt(bi)) },
            .float => |bf| return .{ .float = af * bf },
            else => {},
        },

        else => {},
    }

    const ar = asRational(a) catch null;
    const br = asRational(b) catch null;

    if (ar != null and br != null) {
        return fromRational(try ar.?.mul(br.?));
    }

    return makeBinary(allocator, .multiply, a, b);
}

pub fn div(allocator: std.mem.Allocator, a: Expr, b: Expr) EvalError!Expr {
    if (isZero(b)) return error.DivideByZero;
    if (isZero(a)) return .{ .integer = 0 };
    if (isOne(b)) return a;

    switch (a) {
        .integer => |ai| switch (b) {
            .integer => |bi| {
                if (@mod(ai, bi) == 0) return .{ .integer = @divTrunc(ai, bi) };

                return fromRational(try Rational.init(ai, bi));
            },
            .float => |bf| return .{ .float = @as(f64, @floatFromInt(ai)) / bf },
            else => {},
        },

        .float => |af| switch (b) {
            .integer => |bi| return .{ .float = af / @as(f64, @floatFromInt(bi)) },
            .float => |bf| return .{ .float = af / bf },
            else => {},
        },

        else => {},
    }

    const ar = asRational(a) catch null;
    const br = asRational(b) catch null;

    if (ar != null and br != null) {
        return fromRational(try ar.?.div(br.?));
    }

    return makeBinary(allocator, .divide, a, b);
}

pub fn pow(allocator: std.mem.Allocator, base: Expr, exp: Expr) EvalError!Expr {
    if (isZero(exp)) return .{ .integer = 1 }; // includes 0^0 for now
    if (isOne(exp)) return base;
    if (isOne(base)) return .{ .integer = 1 };

    const e = switch (exp) {
        .integer => |x| x,
        .float, .rational => return EvalError.ExponentNotInteger, // Future: fractional powers / roots
        else => return makeBinary(allocator, .power, base, exp),
    };

    if (isZero(base)) {
        if (e < 0) return EvalError.DivideByZero;
        return .{ .integer = 0 };
    }

    return switch (base) {
        .integer => |b| {
            if (e < 0) {
                return fromRational(try Rational.fromInt(b).powInt(e));
            }

            return .{
                .integer = std.math.powi(i64, b, e) catch |err| switch (err) {
                    error.Overflow => return EvalError.IntegerOverflow,
                    error.Underflow => return EvalError.IntegerUnderflow,
                },
            };
        },

        .float => |b| {
            return .{
                .float = std.math.pow(f64, b, @as(f64, @floatFromInt(e))),
            };
        },

        .rational => |b| {
            return fromRational(try b.powInt(e));
        },

        else => {
            return makeBinary(allocator, .power, base, exp);
        },
    };
}

pub fn negate(allocator: std.mem.Allocator, e: Expr) EvalError!Expr {
    return switch (e) {
        .integer => |value| .{ .integer = -value },
        .float => |value| .{ .float = -value },

        .unary => |u| switch (u.op) {
            .negate => u.expr.*,
        },

        else => blk: {
            const er = asRational(e) catch null;

            if (er != null) {
                break :blk fromRational(try er.?.negate());
            }

            const expr = try allocator.create(Expr);
            expr.* = e;

            break :blk .{
                .unary = .{
                    .op = .negate,
                    .expr = expr,
                },
            };
        },
    };
}

fn isZero(e: Expr) bool {
    return switch (e) {
        .integer => |i| i == 0,
        .float => |f| f == 0,
        .rational => |r| r.num == 0,
        else => false,
    };
}

fn isOne(e: Expr) bool {
    return switch (e) {
        .integer => |i| i == 1,
        .float => |f| f == 1,
        .rational => |r| r.num == r.den,
        else => false,
    };
}

fn makeBinary(
    allocator: std.mem.Allocator,
    op: BinaryOp,
    left_expr: Expr,
    right_expr: Expr,
) EvalError!Expr {
    const left = try allocator.create(Expr);
    left.* = left_expr;

    const right = try allocator.create(Expr);
    right.* = right_expr;

    return .{
        .binary = .{
            .op = op,
            .left = left,
            .right = right,
        },
    };
}
