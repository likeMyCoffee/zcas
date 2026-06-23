// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
// none

test "division | integer and rational results" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("10 / 2", .{ .integer = 5 });
    try cli.expectCalculatedExpr("20 / 3", .{ .rational = .{ .num = 20, .den = 3 } });
    try cli.expectCalculatedExpr("2 / 4", .{ .rational = .{ .num = 1, .den = 2 } });
}

test "division | operator precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("1 + 2 / 3", .{ .rational = .{ .num = 5, .den = 3 } });
    try cli.expectCalculatedExpr("(1 + 2) / 3", .{ .integer = 1 });
}
