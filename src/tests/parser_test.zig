// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");
const psr = @import("../parser/parser.zig");
const make = @import("../ast/expr_builder.zig");
const ast = @import("../ast/expr.zig");

// Imported Types
const Ledger = @import("../state/ledger.zig").Ledger;
const Expr = @import("../ast/expr.zig").Expr;

test "parser | multiplication precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "1+2*3",
        try make.binary(
            allocator,
            .add,
            make.int(1),
            try make.binary(allocator, .multiply, make.int(2), make.int(3)),
        ),
        ledger,
    );
}

test "parser | parentheses override precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "(1+2)*3",
        try make.binary(
            allocator,
            .multiply,
            try make.binary(allocator, .add, make.int(1), make.int(2)),
            make.int(3),
        ),
        ledger,
    );
}

test "parser | power is higher precedence than unary minus" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "-2^2",
        try make.unary(
            allocator,
            .negate,
            try make.binary(allocator, .power, make.int(2), make.int(2)),
        ),
        ledger,
    );
}

test "parser | parenthesized negative" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "(-2)^2",
        try make.binary(
            allocator,
            .power,
            try make.unary(allocator, .negate, make.int(2)),
            make.int(2),
        ),
        ledger,
    );
}

test "parser | power is right associative" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "2^3^4",
        try make.binary(
            allocator,
            .power,
            make.int(2),
            try make.binary(allocator, .power, make.int(3), make.int(4)),
        ),
        ledger,
    );
}

test "parser | function call" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "sin(pi)",
        try make.call1(
            allocator,
            "sin",
            make.symbol("pi"),
        ),
        ledger,
    );
}

test "parser | nested function calls" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "sin(cos(pi))",
        try make.call1(
            allocator,
            "sin",
            try make.call1(
                allocator,
                "cos",
                make.symbol("pi"),
            ),
        ),
        ledger,
    );
}

test "parser | error case incomplete #1" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectParseError(
        allocator,
        "1+",
        ledger,
        psr.ParserError.ExpectedExpression,
    );
}

test "parser | error case incomplete #2" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectParseError(
        allocator,
        "sin(",
        ledger,
        psr.ParserError.ExpectedExpression,
    );
}

test "parser | multiple argument function" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();
    const ledger = &cli.session.ledger;

    const allocator = cli.scratch_arena.allocator();

    try expectExpr(
        allocator,
        "f(x,y,z)",
        try make.call(
            allocator,
            "f",
            &.{ make.symbol("x"), make.symbol("y"), make.symbol("z") },
        ),
        ledger,
    );
}

fn expectExpr(
    allocator: std.mem.Allocator,
    input: []const u8,
    expected: Expr,
    ledger: *Ledger,
) !void {
    var parser = try psr.Parser.init(allocator, input, ledger);

    const expr = (try parser.parse()).*;

    try std.testing.expect(ast.eql(expected, expr));
}

fn expectParseError(
    allocator: std.mem.Allocator,
    input: []const u8,
    ledger: *Ledger,
    expected_error: anyerror,
) !void {
    var parser = try psr.Parser.init(allocator, input, ledger);

    try std.testing.expectError(
        expected_error,
        parser.parse(),
    );

    try std.testing.expect(!ledger.isEmpty());
}
