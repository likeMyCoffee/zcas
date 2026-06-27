// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const msg = @import("../presentation/message.zig");
const evl = @import("../evaluator/evaluator.zig");
const lgr = @import("../state/ledger.zig");

// Imported Types
const PrintContext = @import("../state/context.zig").PrintContext;
const EvalContext = @import("../state/context.zig").EvalContext;
const Culture = @import("../state/context.zig").Culture;
const Expr = @import("../ast/expr.zig").Expr;
const UnaryOp = @import("../ast/expr.zig").UnaryOp;
const BinaryOp = @import("../ast/expr.zig").BinaryOp;
const Rational = @import("../evaluator/types/rational.zig").Rational;

const PrintError = std.Io.Writer.Error;
const EvalError = @import("../evaluator/evaluator.zig").EvalError;

pub const Printer = struct {
    context: PrintContext,

    pub fn init(context: PrintContext) Printer {
        return .{ .context = context };
    }

    pub fn printNewline(self: *const Printer, writer: *std.Io.Writer) PrintError!void {
        _ = self;
        try writer.print("\n", .{});
    }

    pub fn printString(self: *const Printer, writer: *std.Io.Writer, comptime fmt: []const u8, args: anytype) PrintError!void {
        _ = self;
        try writer.print(fmt, args);
    }

    pub fn printTemplate(self: *const Printer, writer: *std.Io.Writer, comptime template: msg.MessageId, args: anytype) PrintError!void {
        try writer.print(
            msg.template(self.context.culture, template),
            args,
        );
    }

    pub fn printLParen(self: *const Printer, writer: *std.Io.Writer) PrintError!void {
        _ = self;
        try writer.print("(", .{});
    }

    pub fn printRParen(self: *const Printer, writer: *std.Io.Writer) PrintError!void {
        _ = self;
        try writer.print(")", .{});
    }

    pub fn printInteger(self: *const Printer, writer: *std.Io.Writer, value: i64) PrintError!void {
        _ = self;
        try writer.print("{d}", .{value});
    }

    pub fn printFloat(self: *const Printer, writer: *std.Io.Writer, value: f64) PrintError!void {
        if (value == 0.0) {
            try writer.print(
                "{d:.[1]}",
                .{ value, self.context.significant_digits - 1 },
            );
            return;
        }

        const magnitude = @floor(std.math.log10(@abs(value)));
        const places = @max(0, @as(i32, @intCast(self.context.significant_digits)) - 1 - @as(i32, @intFromFloat(magnitude)));

        try writer.print("{d:.[1]}", .{ value, places });
    }

    pub fn printRational(self: *const Printer, writer: *std.Io.Writer, value: Rational) PrintError!void {
        _ = self;
        try writer.print("{d}/{d}", .{ value.num, value.den });
    }

    pub fn printSymbol(self: *const Printer, writer: *std.Io.Writer, symbol: []const u8) PrintError!void {
        _ = self;
        if (std.mem.eql(u8, symbol, "pi")) {
            try writer.print("π", .{});
        } else if (std.mem.eql(u8, symbol, "*")) {
            try writer.print("·", .{});
        } else {
            try writer.print("{s}", .{symbol});
        }
    }

    pub fn printUnaryOp(self: *const Printer, writer: *std.Io.Writer, op: UnaryOp) PrintError!void {
        _ = self;
        return switch (op) {
            .negate => try writer.print("-", .{}),
        };
    }

    pub fn printBinaryOp(self: *const Printer, writer: *std.Io.Writer, op: BinaryOp) PrintError!void {
        _ = self;
        return switch (op) {
            .add => try writer.print(" + ", .{}),
            .subtract => try writer.print(" - ", .{}),
            .multiply => try writer.print("·", .{}),
            .divide => try writer.print("/", .{}),
            .power => try writer.print("^", .{}),
        };
    }

    pub fn printExprList(self: *const Printer, writer: *std.Io.Writer, expr_list: []*Expr) PrintError!void {
        for (expr_list, 0..) |expr, i| {
            if (i != 0) try writer.print(", ", .{});
            try self.printExpr(writer, expr, true);
        }
    }

    pub fn printExpr(self: *const Printer, writer: *std.Io.Writer, expr: *const Expr, in_paren: bool) PrintError!void {
        switch (expr.*) {
            .integer => |i| try self.printInteger(writer, i),
            .float => |f| try self.printFloat(writer, f),
            .rational => |r| try self.printRational(writer, r),
            .symbol => |s| try self.printSymbol(writer, s),
            .unary => |u| switch (u.op) {
                .negate => {
                    try self.printUnaryOp(writer, .negate);
                    try self.printLParen(writer);
                    try self.printExpr(writer, u.expr, true);
                    try self.printRParen(writer);
                },
            },

            .binary => |b| {
                if (!in_paren) try self.printLParen(writer);
                try self.printExpr(writer, b.left, false);
                try self.printBinaryOp(writer, b.op);
                try self.printExpr(writer, b.right, false);
                if (!in_paren) try self.printRParen(writer);
            },

            .call => |c| {
                try self.printSymbol(writer, c.name);
                try self.printLParen(writer);
                try self.printExprList(writer, c.args);
                try self.printRParen(writer);
            },
        }
    }

    pub fn printASTTree(self: *const Printer, expr: *const Expr, writer: *std.Io.Writer, indent: usize) std.Io.Writer.Error!void {
        try writeIndent(writer, indent);

        switch (expr.*) {
            .integer => |value| {
                try writer.print("{s}({d})\n", .{ @tagName(expr.*), value });
            },

            .float => |value| {
                try writer.print("{s}({d})\n", .{ @tagName(expr.*), value });
            },

            .rational => |value| {
                try writer.print("{s}({f})\n", .{ @tagName(expr.*), value });
            },

            .symbol => |symbol| {
                try writer.print("{s}({s})\n", .{ @tagName(expr.*), symbol });
            },

            .binary => |bin| {
                try writer.print("{s}\n", .{@tagName(bin.op)});
                try self.printASTTree(bin.left, writer, indent + 2);
                try self.printASTTree(bin.right, writer, indent + 2);
            },

            .unary => |un| {
                try writer.print("{s}\n", .{@tagName(un.op)});
                try self.printASTTree(un.expr, writer, indent + 2);
            },

            .call => |call| {
                try writer.print("{s}(...)\n", .{call.name});
                for (call.args) |arg| {
                    try self.printASTTree(arg, writer, indent + 2);
                }
            },
        }
    }

    pub fn printEvalTree(self: *const Printer, context: *EvalContext, allocator: std.mem.Allocator, expr: *const Expr, writer: *std.Io.Writer, indent: usize) EvalError!void {
        try writeIndent(writer, indent);

        const value = try evl.eval(context, allocator, expr);
        const valueType = @tagName(value);

        switch (value) {
            .integer => {
                try writer.print("{s} = {d}\n", .{ valueType, value.integer });
            },

            .float => {
                try writer.print("{s} = {d}\n", .{ valueType, value.float });
            },

            .rational => {
                try writer.print("{s} = {f}\n", .{ valueType, value.rational });
            },

            .symbol => {
                try writer.print("{s} = {s}\n", .{ valueType, value.symbol });
            },

            .binary => |bin| {
                try writer.print("{s} : {s} = {f}\n", .{ @tagName(bin.op), valueType, value });
                try self.printEvalTree(context, allocator, bin.left, writer, indent + 2);
                try self.printEvalTree(context, allocator, bin.right, writer, indent + 2);
            },

            .unary => |un| {
                try writer.print("{s} : {s} = {f}\n", .{ @tagName(un.op), valueType, value });
                try self.printEvalTree(context, allocator, un.expr, writer, indent + 2);
            },

            .call => |call| {
                try writer.print("{s} = {s}\n", .{ valueType, value.call.name });
                for (call.args) |arg| {
                    try self.printEvalTree(context, allocator, arg, writer, indent + 2);
                }
            },
        }
    }

    pub fn printLedger(
        self: *const Printer,
        writer: *std.Io.Writer,
        ledger: *const lgr.Ledger,
        culture: Culture,
    ) !void {
        for (ledger.items.items) |ledger_item| {
            try self.printLedgerItem(ledger_item, writer, culture);
            try self.printNewline(writer);
        }
    }

    fn printSeverityPrefix(
        ledger_item: lgr.LedgerItem,
        writer: *std.Io.Writer,
    ) !void {
        switch (ledger_item.severity) {
            .info => {},
            .warning => try writer.print("warning: ", .{}),
            .fail => try writer.print("error: ", .{}),
        }
    }

    fn printLedgerItem(
        self: *const Printer,
        ledger_item: lgr.LedgerItem,
        writer: *std.Io.Writer,
        culture: Culture,
    ) !void {
        try printSeverityPrefix(ledger_item, writer);

        switch (ledger_item.message_id) {
            .unexpected_char => switch (ledger_item.args) {
                .unexpected_char_args => |a| try writer.print(
                    msg.template(culture, .unexpected_char),
                    .{a.ch},
                ),
                else => unreachable,
            },
            .unexpected_token => switch (ledger_item.args) {
                .unexpected_token_args => |a| try writer.print(
                    msg.template(culture, .unexpected_token),
                    .{
                        a.expected.display(),
                        a.found.display(),
                    },
                ),
                else => unreachable,
            },
            .expected_expression,
            .expected_closing_paren,
            .integer_overflow,
            .divide_by_zero,
            .exponent_not_integer,
            => try writer.writeAll(
                msg.template(culture, ledger_item.message_id),
            ),
            .numeric_mode => switch (ledger_item.args) {
                .numeric_mode_args => |a| try writer.print(
                    msg.template(culture, .numeric_mode),
                    .{
                        msg.string(culture, msg.numericModeToString(a.numeric_mode)),
                    },
                ),
                else => unreachable,
            },
            .angle_mode => switch (ledger_item.args) {
                .angle_mode_args => |a| try writer.print(
                    msg.template(culture, .angle_mode),
                    .{
                        msg.string(culture, msg.angleModeToString(a.angle_mode)),
                    },
                ),
                else => unreachable,
            },
            .numeric_mode_changed => switch (ledger_item.args) {
                .numeric_mode_args => |a| try writer.print(
                    msg.template(culture, .numeric_mode_changed),
                    .{
                        msg.string(culture, msg.numericModeToString(a.numeric_mode)),
                    },
                ),
                else => unreachable,
            },
            .angle_mode_changed => switch (ledger_item.args) {
                .angle_mode_args => |a| try writer.print(
                    msg.template(culture, .angle_mode_changed),
                    .{
                        msg.string(culture, msg.angleModeToString(a.angle_mode)),
                    },
                ),
                else => unreachable,
            },
            .precision_changed => switch (ledger_item.args) {
                .precision_changed_args => |a| try writer.print(
                    msg.template(culture, .precision_changed),
                    .{
                        a.precision,
                    },
                ),
                else => unreachable,
            },
            .context_status => switch (ledger_item.args) {
                .context_status_args => |a| try writer.print(
                    msg.template(culture, .context_status),
                    .{
                        msg.string(culture, msg.numericModeToString(a.context.numeric.mode)),
                        msg.string(culture, msg.angleModeToString(a.context.angle.mode)),
                        a.context.print.significant_digits,
                    },
                ),
                else => unreachable,
            },

            .usage_precision,
            .usage_token,
            .usage_ast,
            .usage_eval,
            .help,
            => try writer.writeAll(msg.template(culture, ledger_item.message_id)),

            .token_view => try writer.print(
                "TODO TOKEN response for {s}",
                .{@tagName(ledger_item.message_id)},
            ),
            .ast_view => switch (ledger_item.args) {
                .ast_view_args => |a| try self.printASTTree(a.expr, writer, 0),
                else => unreachable,
            },
            .eval_view => switch (ledger_item.args) {
                .eval_view_args => |a| {
                    try self.printEvalTree(a.context, a.allocator, a.expr, writer, 0);
                },
                else => unreachable,
            },
            .unknown_command => switch (ledger_item.args) {
                .unknown_command_args => |a| try writer.print(msg.template(
                    culture,
                    .unknown_command,
                ), .{a.command}),
                else => unreachable,
            },
            .unknown_function => switch (ledger_item.args) {
                .unknown_function_args => |a| try writer.print(msg.template(
                    culture,
                    .unknown_function,
                ), .{a.function}),
                else => unreachable,
            },
            .arg_count => switch (ledger_item.args) {
                .arg_count_args => |a| try writer.print(
                    msg.template(culture, .arg_count),
                    .{ a.func_name, a.expected, a.actual },
                ),
                else => unreachable,
            },
            .arg_count_min => switch (ledger_item.args) {
                .arg_count_min_args => |a| try writer.print(
                    msg.template(culture, .arg_count_min),
                    .{ a.func_name, a.min, a.actual },
                ),
                else => unreachable,
            },
            else => try writer.print(
                "Undefined response for {s}",
                .{@tagName(ledger_item.message_id)},
            ),
        }
    }

    fn writeIndent(writer: *std.Io.Writer, indent: usize) !void {
        for (0..indent) |_| {
            try writer.print(" ", .{});
        }
    }
};
