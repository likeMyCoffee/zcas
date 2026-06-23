// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");
const lgr = @import("../state/ledger.zig");
const lxr = @import("../lexer/lexer.zig");

// Imported Types
const TokenKind = @import("../lexer/token.zig").TokenKind;
const Ledger = @import("../state/ledger.zig").Ledger;

test "lexer | emits all token types" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKind("1", .integer, ledger);
    try expectKind("a", .identifier, ledger);

    try expectKind("+", .plus, ledger);
    try expectKind("-", .minus, ledger);
    try expectKind("*", .star, ledger);
    try expectKind("/", .slash, ledger);
    try expectKind("^", .caret, ledger);

    try expectKind("(", .l_paren, ledger);
    try expectKind(")", .r_paren, ledger);
    try expectKind(",", .comma, ledger);
}

test "lexer | emits multi character token types" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKind("123", .integer, ledger);
    try expectKind("1.23", .float, ledger);
    try expectKind("pi", .identifier, ledger);
}

test "lexer | parses numeric values" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectInteger("123", 123, ledger);
    try expectFloat("1.23", 1.23, ledger);
    try expectFloat(".5", 0.5, ledger);
    try expectFloat("1.", 1.0, ledger);
}

test "lexer | emits identifiers" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKind("hello_world", .identifier, ledger);
    try expectKind("var123", .identifier, ledger);
}

test "lexer | parses identifiers" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectIdentifier("pi", "pi", ledger);
    try expectIdentifier("hello_world", "hello_world", ledger);
    try expectIdentifier("var123", "var123", ledger);
}

test "lexer | ignores whitespace" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKinds("  \t 12  +  \n 34 ", &.{
        .integer,
        .plus,
        .integer,
        .eof,
    }, ledger);
}

test "lexer | minus is separate token" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKinds("-5", &.{
        .minus,
        .integer,
        .eof,
    }, ledger);
}

test "lexer | rejects invalid characters" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    var lexer = lxr.Lexer.init("@", ledger);

    try std.testing.expectError(
        lxr.LexerError.UnexpectedCharacter,
        lexer.next(),
    );
}

test "lexer | emits statements of tokens" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectKinds("12 + 34", &.{
        .integer,
        .plus,
        .integer,
        .eof,
    }, ledger);

    try expectKinds("1 / 2 * 3", &.{
        .integer,
        .slash,
        .integer,
        .star,
        .integer,
        .eof,
    }, ledger);

    try expectKinds("(pi / 2) * 3^2 - 3.2", &.{
        .l_paren,
        .identifier,
        .slash,
        .integer,
        .r_paren,
        .star,
        .integer,
        .caret,
        .integer,
        .minus,
        .float,
        .eof,
    }, ledger);
}

test "lexer | error cases" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    try expectLexError(
        "@",
        ledger,
        lxr.LexerError.UnexpectedCharacter,
    );
}

fn expectKind(input: []const u8, expected: TokenKind, ledger: *Ledger) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    const tok = try lexer.next();
    try std.testing.expectEqual(expected, tok.kind);
}

fn expectKinds(input: []const u8, expected: []const TokenKind, ledger: *Ledger) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    for (expected) |kind| {
        const tok = try lexer.next();
        try std.testing.expectEqual(kind, tok.kind);
    }
}

fn expectInteger(input: []const u8, expected: i64, ledger: *Ledger) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    const tok = try lexer.next();
    try std.testing.expectEqual(TokenKind.integer, tok.kind);
    try std.testing.expectEqual(expected, tok.int_value.?);
}

fn expectFloat(input: []const u8, expected: f64, ledger: *Ledger) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    const tok = try lexer.next();
    try std.testing.expectEqual(TokenKind.float, tok.kind);
    try std.testing.expectApproxEqAbs(expected, tok.float_value.?, 1e-12);
}

fn expectIdentifier(input: []const u8, expected: []const u8, ledger: *Ledger) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    const tok = try lexer.next();
    try std.testing.expectEqual(TokenKind.identifier, tok.kind);
    try std.testing.expectEqualStrings(expected, tok.lexeme);
}

fn expectLexError(
    input: []const u8,
    ledger: *lgr.Ledger,
    expected_error: anyerror,
) !void {
    var lexer = lxr.Lexer.init(input, ledger);

    try std.testing.expectError(
        expected_error,
        lexer.next(),
    );

    try std.testing.expect(!ledger.isEmpty());
}
