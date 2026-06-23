// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
// none

test "rational | identities" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("3 / 3", .{ .integer = 1 });
    try cli.expectCalculatedExpr("(1 + 2) / 3", .{ .integer = 1 });
    try cli.expectCalculatedExpr("-5 / -5", .{ .integer = 1 });
}

test "rational | normalization" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("2 / 4", .{ .rational = .{ .num = 1, .den = 2 } });
    try cli.expectCalculatedExpr("-2 / 4", .{ .rational = .{ .num = -1, .den = 2 } });
    try cli.expectCalculatedExpr("2 / -4", .{ .rational = .{ .num = -1, .den = 2 } });
}

test "rational | precedence" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("1 + 2 / 3", .{ .rational = .{ .num = 5, .den = 3 } });
    try cli.expectCalculatedExpr("1 + 2 ^ -1", .{ .rational = .{ .num = 3, .den = 2 } });
}
