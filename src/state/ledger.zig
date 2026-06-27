// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
const NumericMode = @import("context.zig").NumericMode;
const AngleMode = @import("context.zig").AngleMode;
const PrintContext = @import("context.zig").PrintContext;
const EvalContext = @import("context.zig").EvalContext;
const Culture = @import("context.zig").Culture;
const Token = @import("../lexer/token.zig").Token;
const TokenKind = @import("../lexer/token.zig").TokenKind;
const Expr = @import("../ast/expr.zig").Expr;
const MessageId = @import("../presentation/message.zig").MessageId;

pub const Severity = enum {
    info,
    warning,
    fail,
};

pub const LedgerItem = struct {
    severity: Severity,
    message_id: MessageId,
    // span: ?Span = null,
    args: LedgerMessageArgs = .none,

    pub fn deinit(
        self: *const LedgerItem,
        allocator: std.mem.Allocator,
    ) void {
        switch (self.args) {
            .unknown_command_args => |u| allocator.free(u.command),
            else => {},
        }
    }
};

pub const LedgerMessageArgs = union(enum) {
    none,
    invalid_argument_count: struct {
        expected: usize,
        actual: usize,
    },
    unexpected_char_args: struct {
        ch: u8,
    },
    unexpected_token_args: struct {
        expected: TokenKind,
        found: Token,
    },
    numeric_mode_args: struct {
        numeric_mode: NumericMode,
    },
    angle_mode_args: struct {
        angle_mode: AngleMode,
    },
    precision_changed_args: struct {
        precision: usize,
    },
    context_status_args: struct {
        context: EvalContext,
    },
    token_view_args: struct {
        tokens: *const []Token,
    },
    ast_view_args: struct {
        expr: *Expr,
    },
    eval_view_args: struct {
        context: *EvalContext,
        allocator: std.mem.Allocator,
        expr: *Expr,
    },
    unknown_command_args: struct {
        command: []const u8,
    },
    unknown_function_args: struct {
        function: []const u8,
    },
    arg_count_args: struct {
        func_name: []const u8,
        expected: usize,
        actual: usize,
    },
    arg_count_min_args: struct {
        func_name: []const u8,
        min: usize,
        actual: usize,
    },
};

pub const Ledger = struct {
    allocator: std.mem.Allocator,
    items: std.ArrayList(LedgerItem),

    pub fn init(allocator: std.mem.Allocator) Ledger {
        return .{
            .allocator = allocator,
            .items = std.ArrayList(LedgerItem).empty,
        };
    }

    pub fn deinit(self: *Ledger) void {
        self.clear();
        self.items.deinit(self.allocator);
    }

    pub fn add(self: *Ledger, diagnostic: LedgerItem) !void {
        try self.items.append(self.allocator, diagnostic);
    }

    pub fn info(self: *Ledger, id: MessageId, args: LedgerMessageArgs) !void {
        try self.add(.{
            .severity = .info,
            .message_id = id,
            .args = args,
        });
    }

    pub fn warning(self: *Ledger, id: MessageId, args: LedgerMessageArgs) !void {
        try self.add(.{
            .severity = .warning,
            .message_id = id,
            .args = args,
        });
    }

    pub fn fail(self: *Ledger, id: MessageId, args: LedgerMessageArgs) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = id,
            .args = args,
        });
    }

    pub fn clear(self: *Ledger) void {
        for (self.items.items) |item| {
            item.deinit(self.allocator);
        }

        self.items.clearRetainingCapacity();
    }

    pub fn isEmpty(self: *const Ledger) bool {
        return self.items.items.len == 0;
    }

    pub fn count(self: *const Ledger) usize {
        return self.items.items.len;
    }

    pub fn reportUnexpectedChar(self: *Ledger, ch: u8) !void {
        try self.add(
            .{
                .severity = .fail,
                .message_id = .unexpected_char,
                .args = .{
                    .unexpected_char_args = .{ .ch = ch },
                },
            },
        );
    }

    pub fn reportUnexpectedToken(self: *Ledger, expected: TokenKind, found: Token) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .unexpected_token,
            .args = .{
                .unexpected_token_args = .{
                    .expected = expected,
                    .found = found,
                },
            },
        });
    }

    pub fn reportIntegerOverflow(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .integer_overflow,
            .args = .none,
        });
    }

    pub fn reportIntegerUnderflow(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .integer_underflow,
            .args = .none,
        });
    }

    pub fn reportDivideByZero(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .divide_by_zero,
            .args = .none,
        });
    }

    pub fn reportExponentNotInteger(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .exponent_not_integer,
            .args = .none,
        });
    }

    pub fn reportExpectedExpression(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .expected_expression,
            .args = .none,
        });
    }

    pub fn reportExpectedClosingParen(self: *Ledger) !void {
        try self.add(.{
            .severity = .fail,
            .message_id = .expected_closing_paren,
            .args = .none,
        });
    }

    pub fn reportNumericMode(self: *Ledger, mode: NumericMode) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .numeric_mode,
            .args = .{
                .numeric_mode_args = .{
                    .numeric_mode = mode,
                },
            },
        });
    }

    pub fn reportAngleMode(self: *Ledger, mode: AngleMode) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .angle_mode,
            .args = .{
                .angle_mode_args = .{
                    .angle_mode = mode,
                },
            },
        });
    }

    pub fn reportNumericModeChange(self: *Ledger, mode: NumericMode) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .numeric_mode_changed,
            .args = .{
                .numeric_mode_args = .{
                    .numeric_mode = mode,
                },
            },
        });
    }

    pub fn reportAngleModeChange(self: *Ledger, mode: AngleMode) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .angle_mode_changed,
            .args = .{
                .angle_mode_args = .{
                    .angle_mode = mode,
                },
            },
        });
    }

    pub fn reportPrecisionChange(self: *Ledger, significant_digits: usize) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .precision_changed,
            .args = .{
                .precision_changed_args = .{
                    .precision = significant_digits,
                },
            },
        });
    }

    pub fn reportContext(self: *Ledger, context: EvalContext) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .context_status,
            .args = .{
                .context_status_args = .{
                    .context = context,
                },
            },
        });
    }

    pub fn reportPrecisionUsage(self: *Ledger) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .usage_precision,
            .args = .none,
        });
    }

    pub fn reportTokenUsage(self: *Ledger) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .usage_token,
            .args = .none,
        });
    }

    pub fn reportASTUsage(self: *Ledger) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .usage_ast,
            .args = .none,
        });
    }

    pub fn reportEvalUsage(self: *Ledger) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .usage_eval,
            .args = .none,
        });
    }

    pub fn reportHelp(self: *Ledger) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .help,
            .args = .none,
        });
    }

    pub fn reportTokens(self: *Ledger, tokens: *const []Token) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .token_view,
            .args = .{
                .token_view_args = .{
                    .tokens = tokens,
                },
            },
        });
    }

    pub fn reportAST(self: *Ledger, expr: *Expr) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .ast_view,
            .args = .{
                .ast_view_args = .{
                    .expr = expr,
                },
            },
        });
    }

    pub fn reportEval(self: *Ledger, context: *EvalContext, allocator: std.mem.Allocator, expr: *Expr) !void {
        try self.add(.{
            .severity = .info,
            .message_id = .eval_view,
            .args = .{
                .eval_view_args = .{
                    .context = context,
                    .allocator = allocator,
                    .expr = expr,
                },
            },
        });
    }

    pub fn reportUnknownCommand(self: *Ledger, command: []const u8) !void {
        const command_copy: []const u8 = try self.allocator.dupe(u8, command);

        try self.add(.{
            .severity = .fail,
            .message_id = .unknown_command,
            .args = .{
                .unknown_command_args = .{
                    .command = command_copy,
                },
            },
        });
    }

    pub fn reportInvalidArgumentCount(self: *Ledger, func_name: []const u8, expected: usize, actual: usize) !void {
        const func_name_copy: []const u8 = try self.allocator.dupe(u8, func_name);

        try self.add(.{
            .severity = .fail,
            .message_id = .arg_count,
            .args = .{
                .arg_count_args = .{
                    .func_name = func_name_copy,
                    .expected = expected,
                    .actual = actual,
                },
            },
        });
    }

    pub fn reportInvalidArgumentCountMin(self: *Ledger, func_name: []const u8, min: usize, actual: usize) !void {
        const func_name_copy: []const u8 = try self.allocator.dupe(u8, func_name);

        try self.add(.{
            .severity = .fail,
            .message_id = .arg_count_min,
            .args = .{
                .arg_count_min_args = .{
                    .func_name = func_name_copy,
                    .min = min,
                    .actual = actual,
                },
            },
        });
    }

    pub fn reportUnknownFunction(self: *Ledger, func_name: []const u8) !void {
        const func_name_copy: []const u8 = try self.allocator.dupe(u8, func_name);

        try self.add(.{
            .severity = .fail,
            .message_id = .unknown_function,
            .args = .{
                .unknown_function_args = .{
                    .function = func_name_copy,
                },
            },
        });
    }
};
