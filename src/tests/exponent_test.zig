// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
// none

test "exponent | associativity" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("2^3^2", .{ .integer = 512 }); // 2^(3^2), not (2^3)^2
}

test "exponent | zero exponent behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("0^0", .{ .integer = 1 });
    try cli.expectCalculatedExpr("11^0", .{ .integer = 1 });
}

test "exponent | negative exponent behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("3^-1", .{ .rational = .{ .num = 1, .den = 3 } });
}

test "exponent | negative base exponents" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("(-2)^2", .{ .integer = 4 });
    try cli.expectCalculatedExpr("(-2)^3", .{ .integer = -8 });
}

test "exponent | unary minus and exponent precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("-2^2", .{ .integer = -4 });
    try cli.expectCalculatedExpr("-(2^2)", .{ .integer = -4 });
}

test "exponent | rational powers" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("(2 / 3)^2", .{ .rational = .{ .num = 4, .den = 9 } });
    try cli.expectCalculatedExpr("(2 / 3)^-2", .{ .rational = .{ .num = 9, .den = 4 } });
}
