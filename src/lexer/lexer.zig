// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");

// Imported Types
const Token = @import("token.zig").Token;
const TokenKind = @import("token.zig").TokenKind;

pub const LexerError =
    std.mem.Allocator.Error || error{
        IntegerOverflow,
        UnexpectedCharacter,
    };

pub const Lexer = struct {
    input: []const u8,
    index: usize = 0,
    ledger: *lgr.Ledger,

    pub fn init(input: []const u8, ledger: *lgr.Ledger) Lexer {
        return .{
            .input = input,
            .ledger = ledger,
        };
    }

    pub fn next(self: *Lexer) LexerError!Token {
        self.skipWhitespace();
        const start = self.index;

        if (self.isAtEnd()) {
            return .{ .kind = .eof, .lexeme = "", .offset = start };
        }

        const ch = self.advance();
        return switch (ch) {
            '+' => .{ .kind = .plus, .lexeme = self.input[start..self.index], .offset = start },
            '-' => .{ .kind = .minus, .lexeme = self.input[start..self.index], .offset = start },
            '*' => .{ .kind = .star, .lexeme = self.input[start..self.index], .offset = start },
            '/' => .{ .kind = .slash, .lexeme = self.input[start..self.index], .offset = start },
            '^' => .{ .kind = .caret, .lexeme = self.input[start..self.index], .offset = start },
            '(' => .{ .kind = .l_paren, .lexeme = self.input[start..self.index], .offset = start },
            ')' => .{ .kind = .r_paren, .lexeme = self.input[start..self.index], .offset = start },
            ',' => .{ .kind = .comma, .lexeme = self.input[start..self.index], .offset = start },

            '0'...'9', '.' => blk: {
                var seen_dot = (ch == '.');
                var seen_digit = std.ascii.isDigit(ch);

                while (!self.isAtEnd()) {
                    const nextch = self.peek();

                    if (std.ascii.isDigit(nextch)) {
                        seen_digit = true;
                        _ = self.advance();
                    } else if (nextch == '.' and !seen_dot) {
                        seen_dot = true;
                        _ = self.advance();
                    } else {
                        break;
                    }
                }

                if (!seen_digit) return {
                    try self.ledger.reportUnexpectedChar(ch);
                    return LexerError.UnexpectedCharacter;
                };

                const text = self.input[start..self.index];

                if (seen_dot) {
                    break :blk .{
                        .kind = .float,
                        .lexeme = text,
                        .float_value = std.fmt.parseFloat(f64, text) catch return {
                            try self.ledger.reportUnexpectedChar(ch);
                            return LexerError.UnexpectedCharacter;
                        },
                        .offset = start,
                    };
                }

                break :blk .{
                    .kind = .integer,
                    .lexeme = text,
                    .int_value = std.fmt.parseInt(i64, text, 10) catch |err| switch (err) {
                        error.Overflow => {
                            try self.ledger.reportIntegerOverflow();
                            return LexerError.IntegerOverflow;
                        },
                        error.InvalidCharacter => {
                            try self.ledger.reportUnexpectedChar(ch);
                            return LexerError.UnexpectedCharacter;
                        },
                    },
                    .offset = start,
                };
            },

            'a'...'z', 'A'...'Z', '_' => blk: {
                while (!self.isAtEnd() and isIdentContinue(self.peek())) {
                    _ = self.advance();
                }

                const text = self.input[start..self.index];

                break :blk .{
                    .kind = .identifier,
                    .lexeme = text,
                    .offset = start,
                };
            },

            else => {
                try self.ledger.reportUnexpectedChar(ch);
                return LexerError.UnexpectedCharacter;
            },
        };
    }

    fn isIdentContinue(c: u8) bool {
        return std.ascii.isAlphanumeric(c) or c == '_';
    }

    fn skipWhitespace(self: *Lexer) void {
        while (!self.isAtEnd()) {
            switch (self.peek()) {
                ' ', '\t', '\r', '\n' => _ = self.advance(),
                else => return,
            }
        }
    }

    fn isAtEnd(self: Lexer) bool {
        return self.index >= self.input.len;
    }

    fn peek(self: Lexer) u8 {
        return self.input[self.index];
    }

    fn advance(self: *Lexer) u8 {
        const ch = self.input[self.index];
        self.index += 1;
        return ch;
    }
};
