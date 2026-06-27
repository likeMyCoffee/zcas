// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");
const make = @import("../ast/expr_builder.zig");

// Imported Types
// none

test "builtin functions | zero absolute value behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("abs(0)", .{ .integer = 0 });
}

test "builtin functions | integer values" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("abs(5)", .{ .integer = 5 });
    try cli.expectCalculatedExpr("abs(-2)", .{ .integer = 2 });
    try cli.expectCalculatedExpr("abs(2*-3)", .{ .integer = 6 });

    try cli.expectCalculatedExpr("floor(5)", .{ .integer = 5 });
    try cli.expectCalculatedExpr("floor(-2)", .{ .integer = -2 });
    try cli.expectCalculatedExpr("floor(2*-3)", .{ .integer = -6 });

    try cli.expectCalculatedExpr("ceil(5)", .{ .integer = 5 });
    try cli.expectCalculatedExpr("ceil(-2)", .{ .integer = -2 });
    try cli.expectCalculatedExpr("ceil(2*-3)", .{ .integer = -6 });
}

test "builtin functions | float values" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("abs(1.23)", .{ .float = 1.23 });
    try cli.expectCalculatedExpr("abs(-2.34)", .{ .float = 2.34 });
    try cli.expectCalculatedExpr("abs(2.34*-3.45)", .{ .float = 8.073 });

    try cli.expectCalculatedExpr("floor(1.23)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("floor(-2.34)", .{ .integer = -3 });
    try cli.expectCalculatedExpr("floor(2.34*-3.45)", .{ .integer = -9 });

    try cli.expectCalculatedExpr("ceil(1.23)", .{ .integer = 2 });
    try cli.expectCalculatedExpr("ceil(-2.34)", .{ .integer = -2 });
    try cli.expectCalculatedExpr("ceil(2.34*-3.45)", .{ .integer = -8 });
}

test "builtin functions | repeated unary negation" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("abs(--1)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("abs(---1)", .{ .integer = 1 });

    try cli.expectCalculatedExpr("floor(--1)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("floor(---1)", .{ .integer = -1 });

    try cli.expectCalculatedExpr("ceil(--1)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("ceil(---1)", .{ .integer = -1 });

    try cli.expectCalculatedExpr("abs(--1.23)", .{ .float = 1.23 });
    try cli.expectCalculatedExpr("abs(---1.23)", .{ .float = 1.23 });

    try cli.expectCalculatedExpr("floor(--1.23)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("floor(---1.23)", .{ .integer = -2 });

    try cli.expectCalculatedExpr("ceil(--1.23)", .{ .integer = 2 });
    try cli.expectCalculatedExpr("ceil(---1.23)", .{ .integer = -1 });
}

test "builtin functions | symbolic values" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr(
        "abs(x)",
        try make.call1(
            cli.scratch_arena.allocator(),
            "abs",
            make.symbol("x"),
        ),
    );

    try cli.expectCalculatedExpr(
        "floor(x)",
        try make.call1(cli.scratch_arena.allocator(), "floor", make.symbol("x")),
    );

    try cli.expectCalculatedExpr(
        "ceil(x)",
        try make.call1(cli.scratch_arena.allocator(), "ceil", make.symbol("x")),
    );

    // try cli.expectCalculatedExpr("abs(-x)", .{
    //     .call = .{
    //         .name = "abs",
    //         .args = ...
    //     },
    // });
}
