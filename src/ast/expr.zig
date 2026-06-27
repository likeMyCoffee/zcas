// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const Rational = @import("../evaluator/types/rational.zig").Rational;

pub const BinaryOp = enum { add, subtract, multiply, divide, power };
pub const UnaryOp = enum { negate };

pub const Expr = union(enum) {
    integer: i64,
    float: f64,
    rational: Rational,
    symbol: []const u8,

    unary: Unary,
    binary: Binary,
    call: Call,

    pub const Unary = struct {
        op: UnaryOp,
        expr: *Expr,
    };

    pub const Binary = struct {
        op: BinaryOp,
        left: *Expr,
        right: *Expr,
    };

    pub const Call = struct {
        name: []const u8,
        args: []*Expr,
    };

    fn opString(op: BinaryOp) []const u8 {
        return switch (op) {
            .add => " + ",
            .subtract => " - ",
            .multiply => " * ",
            .divide => " / ",
            .power => "^",
        };
    }

    pub fn format(self: Expr, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (self) {
            .integer => |i| try writer.print("{d}", .{i}),
            .float => |f| try writer.print("{d}", .{f}),
            .rational => |r| try writer.print("{f}", .{r}),
            .symbol => |s| try writer.print("{s}", .{s}),
            .unary => |u| switch (u.op) {
                .negate => try writer.print("-({f})", .{u.expr.*}),
            },

            .binary => |b| {
                try writer.print("({f} ", .{b.left.*});
                try writer.print("{s}", .{opString(b.op)});
                try writer.print(" {f})", .{b.right.*});
            },

            .call => |c| {
                try writer.print("{s}(", .{c.name});
                for (c.args, 0..) |arg, i| {
                    if (i != 0) try writer.print(", ", .{});
                    try writer.print("{f}", .{arg.*});
                }
                try writer.print(")", .{});
            },
        }
    }
};

pub fn eql(
    a: Expr,
    b: Expr,
) bool {
    return switch (a) {
        .integer => |av| switch (b) {
            .integer => |bv| av == bv,
            else => false,
        },

        .float => |av| switch (b) {
            .float => |bv| av == bv,
            else => false,
        },

        .rational => |ar| switch (b) {
            .rational => |br| (ar.num == br.num) and (ar.den == br.den),
            else => false,
        },

        .symbol => |an| switch (b) {
            .symbol => |bn| std.mem.eql(u8, an, bn),
            else => false,
        },

        .unary => |au| switch (b) {
            .unary => |bu| (au.op == bu.op) and eql(au.expr.*, bu.expr.*),
            else => false,
        },

        .binary => |ab| switch (b) {
            .binary => |bb| (ab.op == bb.op) and eql(ab.left.*, bb.left.*) and eql(ab.right.*, bb.right.*),
            else => false,
        },

        .call => |ac| switch (b) {
            .call => |bc| blk: {
                if (!std.mem.eql(u8, ac.name, bc.name)) break :blk false;
                if (ac.args.len != bc.args.len) break :blk false;

                for (ac.args, bc.args) |a_arg, b_arg| {
                    if (!eql(a_arg.*, b_arg.*)) break :blk false;
                }

                break :blk true;
            },
            else => false,
        },
    };
}

pub fn expectEqualExpr(
    expected: Expr,
    result: Expr,
) !void {
    switch (expected) {
        .integer => |expected_value| switch (result) {
            .integer => |result_value| try std.testing.expectEqual(expected_value, result_value),
            else => return error.ExprMismatch,
        },

        .float => |expected_value| switch (result) {
            .float => |result_value| {
                const epsilon = 1e-12;
                try std.testing.expect(@abs(expected_value - result_value) < epsilon);
            },
            else => return error.ExprMismatch,
        },

        .rational => |expected_value| switch (result) {
            .rational => |result_value| {
                try std.testing.expectEqual(expected_value.num, result_value.num);
                try std.testing.expectEqual(expected_value.den, result_value.den);
            },
            else => return error.ExprMismatch,
        },

        .symbol => |expected_name| switch (result) {
            .symbol => |result_name| try std.testing.expectEqualStrings(expected_name, result_name),
            else => return error.ExprMismatch,
        },

        .unary => |expected_unary| switch (result) {
            .unary => |result_unary| {
                try std.testing.expectEqual(expected_unary.op, result_unary.op);
                try expectEqualExpr(expected_unary.expr.*, result_unary.expr.*);
            },
            else => return error.ExprMismatch,
        },

        .binary => |expected_binary| switch (result) {
            .binary => |result_binary| {
                try std.testing.expectEqual(expected_binary.op, result_binary.op);
                try expectEqualExpr(expected_binary.left.*, result_binary.left.*);
                try expectEqualExpr(expected_binary.right.*, result_binary.right.*);
            },
            else => return error.ExprMismatch,
        },

        .call => |expected_call| switch (result) {
            .call => |result_call| {
                try std.testing.expectEqualStrings(expected_call.name, result_call.name);
                try std.testing.expectEqual(expected_call.args.len, result_call.args.len);

                for (expected_call.args, result_call.args) |expected_arg, result_arg| {
                    try expectEqualExpr(expected_arg.*, result_arg.*);
                }
            },
            else => return error.ExprMismatch,
        },
    }
}
