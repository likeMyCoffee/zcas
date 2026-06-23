// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");
const lxr = @import("../lexer/lexer.zig");

// Imported Types
const Token = @import("../lexer/token.zig").Token;

pub const TokenCommandError =
    std.mem.Allocator.Error ||
    lxr.LexerError;

pub fn collectTokens(allocator: std.mem.Allocator, input: []const u8, ledger: *lgr.Ledger) TokenCommandError![]Token {
    var lexer = lxr.Lexer.init(input, ledger);

    var tokens: std.ArrayList(Token) = .empty;
    errdefer tokens.deinit(allocator);

    while (true) {
        const token = try lexer.next();
        try tokens.append(allocator, token);

        if (token.kind == .eof) break;
    }

    return try tokens.toOwnedSlice(allocator);
}
