// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");
const psr = @import("../parser/parser.zig");

// Imported Types
const Expr = @import("../ast/expr.zig").Expr;

pub const ASTCommandError =
    std.mem.Allocator.Error ||
    psr.ParserError;

pub fn collectExpressions(allocator: std.mem.Allocator, input: []const u8, ledger: *lgr.Ledger) ASTCommandError!*Expr {
    var parser = try psr.Parser.init(allocator, input, ledger);

    return try parser.parse();
}
