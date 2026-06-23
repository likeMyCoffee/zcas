// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
// none

test "arithmetic | unary minus" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("-5", .{ .integer = -5 });
    try cli.expectCalculatedExpr("--2", .{ .integer = 2 });
}

test "arithmetic | addition" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("2 + 5", .{ .integer = 7 });
    try cli.expectCalculatedExpr("-2 + 5", .{ .integer = 3 });
    try cli.expectCalculatedExpr("2 + -5", .{ .integer = -3 });
    try cli.expectCalculatedExpr("-2 + -5", .{ .integer = -7 });
}

test "arithmetic | subtraction" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("2 - 5", .{ .integer = -3 });
    try cli.expectCalculatedExpr("-2 - 5", .{ .integer = -7 });
    try cli.expectCalculatedExpr("2 - -5", .{ .integer = 7 });
    try cli.expectCalculatedExpr("-2 - -5", .{ .integer = 3 });
}

test "arithmetic | multiplication" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("2 * 5", .{ .integer = 10 });
    try cli.expectCalculatedExpr("-2 * 5", .{ .integer = -10 });
    try cli.expectCalculatedExpr("2 * -5", .{ .integer = -10 });
    try cli.expectCalculatedExpr("-2 * -5", .{ .integer = 10 });
}

test "arithmetic | operator precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("1 + 2 * 3", .{ .integer = 7 });
    try cli.expectCalculatedExpr("(1 + 2) * 3", .{ .integer = 9 });

    try cli.expectCalculatedExpr("10 - 2 * 3", .{ .integer = 4 });
    try cli.expectCalculatedExpr("(10 - 2) * 3", .{ .integer = 24 });

    try cli.expectCalculatedExpr("1 + 2 ^ 2", .{ .integer = 5 });
    try cli.expectCalculatedExpr("(1 + 2) ^ 2", .{ .integer = 9 });
}

test "arithmetic | zero identity" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("0 + 5", .{ .integer = 5 });
    try cli.expectCalculatedExpr("5 + 0", .{ .integer = 5 });
    try cli.expectCalculatedExpr("5 - 0", .{ .integer = 5 });
    try cli.expectCalculatedExpr("0 - 5", .{ .integer = -5 });
    try cli.expectCalculatedExpr("0 * 5", .{ .integer = 0 });
    try cli.expectCalculatedExpr("5 * 0", .{ .integer = 0 });
}

test "arithmetic | left associativity" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("10 - 3 - 2", .{ .integer = 5 });
    try cli.expectCalculatedExpr("2 * 3 * 4", .{ .integer = 24 });
}
