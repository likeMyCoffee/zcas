// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
// none

pub const TokenKind = enum {
    identifier,
    integer,
    float,
    plus,
    minus,
    star,
    caret,
    slash,
    l_paren,
    r_paren,
    comma,
    eof,

    pub fn display(self: TokenKind) []const u8 {
        return switch (self) {
            .eof => "EOF",
            .l_paren => "(",
            .r_paren => ")",
            .plus => "+",
            .minus => "-",
            .star => "*",
            .slash => "/",
            .caret => "^",
            .comma => ",",
            .identifier => "identifier",
            .integer => "integer",
            .float => "float",
        };
    }
};

pub const Token = struct {
    kind: TokenKind,
    lexeme: []const u8,
    int_value: ?i64 = null,
    float_value: ?f64 = null,
    offset: usize,

    pub fn format(self: Token, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (self.kind) {
            .identifier => try writer.print(
                "{s}({s})",
                .{ @tagName(self.kind), self.lexeme },
            ),

            .integer => try writer.print(
                "{s}({d})",
                .{ @tagName(self.kind), self.int_value.? },
            ),

            .float => try writer.print(
                "{s}({d})",
                .{ @tagName(self.kind), self.float_value.? },
            ),

            else => try writer.print(
                "{s}",
                .{@tagName(self.kind)},
            ),
        }
    }

    pub fn display(self: Token) []const u8 {
        if (self.lexeme.len > 0) return self.lexeme;

        return self.kind.display();
    }
};
