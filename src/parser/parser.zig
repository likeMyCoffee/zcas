// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");
const lxr = @import("../lexer/lexer.zig");

// Imported Types
const Token = @import("../lexer/token.zig").Token;
const TokenKind = @import("../lexer/token.zig").TokenKind;
const Expr = @import("../ast/expr.zig").Expr;
const BinaryOp = @import("../ast/expr.zig").BinaryOp;
const UnaryOp = @import("../ast/expr.zig").UnaryOp;

pub const ParserError =
    lxr.LexerError ||
    error{
        OutOfMemory,
        UnknownBindingPower,
        ExpectedExpression,
        ExpectedClosingParen,
        UnexpectedToken,
    };

const Allocator = std.mem.Allocator;

pub const Parser = struct {
    allocator: Allocator,
    lexer: lxr.Lexer,
    current: Token,
    ledger: *lgr.Ledger,

    pub fn init(allocator: Allocator, input: []const u8, ledger: *lgr.Ledger) !Parser {
        var lexer = lxr.Lexer.init(input, ledger);
        const first = try lexer.next();
        return .{
            .allocator = allocator,
            .lexer = lexer,
            .current = first,
            .ledger = ledger,
        };
    }

    pub fn parse(self: *Parser) ParserError!*Expr {
        const expr = try self.parseExpression(0);
        try self.expect(.eof);
        return expr;
    }

    fn parseExpression(self: *Parser, min_bp: u8) ParserError!*Expr {
        var left = try self.parsePrefix();

        while (true) {
            const bp = infixBindingPower(self.current.kind) orelse break;

            const left_bp = bp[0];
            const right_bp = bp[1];

            if (left_bp < min_bp) break;

            const op_token = self.current.kind;
            try self.advance();

            const right = try self.parseExpression(right_bp);

            left = try self.binary(
                tokenToBinaryOp(op_token),
                left,
                right,
            );
        }

        return left;
    }

    fn parseCall(self: *Parser, name: []const u8) ParserError!*Expr {
        try self.advance(); // consume '('

        var args: std.ArrayList(*Expr) = .empty;
        defer args.deinit(self.allocator);

        if (self.current.kind != .r_paren) {
            while (true) {
                const arg = try self.parseExpression(0);
                try args.append(self.allocator, arg);

                if (self.current.kind != .comma) break;

                try self.advance(); // consume ','
            }
        }

        self.expect(.r_paren) catch {
            try self.ledger.reportExpectedClosingParen();
            return ParserError.ExpectedClosingParen;
        };

        return self.call(name, try args.toOwnedSlice(self.allocator));
    }

    fn parsePrefix(self: *Parser) ParserError!*Expr {
        switch (self.current.kind) {
            .identifier => {
                const name = self.current.lexeme;
                try self.advance();

                if (self.current.kind == .l_paren) {
                    return try self.parseCall(name);
                }

                return self.symbol(name);
            },

            .integer => {
                const value = self.current.int_value.?;
                try self.advance();
                return self.integer(value);
            },

            .float => {
                const value = self.current.float_value.?;
                try self.advance();
                return self.float(value);
            },

            .minus => {
                try self.advance();

                const bp = prefixBindingPower(.minus) orelse return ParserError.UnknownBindingPower;
                const expr = try self.parseExpression(bp);
                return self.unary(.negate, expr);
            },

            .l_paren => {
                try self.advance();

                const expr = try self.parseExpression(0);

                self.expect(.r_paren) catch |err| switch (err) {
                    ParserError.UnexpectedToken => {
                        try self.ledger.reportExpectedClosingParen();
                        return ParserError.ExpectedClosingParen;
                    },
                    else => return err,
                };
                return expr;
            },

            else => {
                try self.ledger.reportExpectedExpression();
                return ParserError.ExpectedExpression;
            },
        }
    }

    fn prefixBindingPower(kind: TokenKind) ?u8 {
        return switch (kind) {
            .minus => 5,

            else => null,
        };
    }

    fn infixBindingPower(kind: TokenKind) ?[2]u8 {
        return switch (kind) {
            .plus, .minus => .{ 1, 2 },
            .star, .slash => .{ 3, 4 },

            .caret => .{ 7, 6 }, // right associative

            else => null,
        };
    }

    fn tokenToBinaryOp(kind: TokenKind) BinaryOp {
        return switch (kind) {
            .plus => .add,
            .minus => .subtract,
            .star => .multiply,
            .slash => .divide,
            .caret => .power,
            else => unreachable,
        };
    }

    fn advance(self: *Parser) !void {
        self.current = try self.lexer.next();
    }

    fn expect(self: *Parser, kind: TokenKind) ParserError!void {
        if (self.current.kind != kind) {
            return ParserError.UnexpectedToken;
        }
        try self.advance();
    }

    fn integer(self: *Parser, value: i64) ParserError!*Expr {
        const node = try self.allocator.create(Expr);
        node.* = .{ .integer = value };
        return node;
    }

    fn float(self: *Parser, value: f64) ParserError!*Expr {
        const node = try self.allocator.create(Expr);
        node.* = .{ .float = value };
        return node;
    }

    fn symbol(self: *Parser, name: []const u8) ParserError!*Expr {
        const node = try self.allocator.create(Expr);
        node.* = .{ .symbol = name };
        return node;
    }

    fn call(
        self: *Parser,
        name: []const u8,
        args: []*Expr,
    ) ParserError!*Expr {
        const expr = try self.allocator.create(Expr);

        expr.* = .{
            .call = .{
                .name = name,
                .args = args,
            },
        };

        return expr;
    }

    fn unary(self: *Parser, op: UnaryOp, expr: *Expr) ParserError!*Expr {
        const node = try self.allocator.create(Expr);
        node.* = .{ .unary = .{ .op = op, .expr = expr } };
        return node;
    }

    fn binary(self: *Parser, op: BinaryOp, left: *Expr, right: *Expr) ParserError!*Expr {
        const node = try self.allocator.create(Expr);
        node.* = .{ .binary = .{ .op = op, .left = left, .right = right } };
        return node;
    }
};
