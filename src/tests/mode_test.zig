// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
const AngleMode = @import("../state/context.zig").AngleMode;
const NumericMode = @import("../state/context.zig").NumericMode;

test "modes | default behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    if (cli.session.context().numeric.mode != .exact) return error.UnexpectedDefaultMode;
    if (cli.session.context().angle.mode != .radians) return error.UnexpectedDefaultMode;
}

test "modes | generic approx behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":approx");

    try cli.expectCalculatedExpr("1/2", .{ .float = 0.5 });
    try cli.expectCalculatedExpr("1/3+1/3+1/3", .{ .float = 1 });
}

test "modes | local approx behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":exact"); // force opposite behavior

    try cli.expectCalculatedExpr("approx(0.5)", .{ .float = 0.5 });
    try cli.expectCalculatedExpr("approx(1/2)", .{ .float = 0.5 });

    // Retest default behavior
    try cli.expectCalculatedExpr("1/2", .{ .rational = .{ .num = 1, .den = 2 } });
}

test "modes | generic exact behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":exact"); // default but forced

    try cli.expectCalculatedExpr("1/2", .{ .rational = .{ .num = 1, .den = 2 } });
    try cli.expectCalculatedExpr("1/3+1/3+1/3", .{ .integer = 1 });
}

test "modes | local exact behavior" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":approx"); // force opposite behavior

    try cli.expectCalculatedExpr("exact(0.5)", .{ .float = 0.5 });
    try cli.expectCalculatedExpr("exact(1/2)", .{ .rational = .{ .num = 1, .den = 2 } });

    // Retest default behavior
    try cli.expectCalculatedExpr("1/2", .{ .float = 0.5 });
}

test "modes | angle modes" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("approx(sin(pi/2))", .{ .float = 1 });

    try cli.runCommand(":deg");
    try cli.expectCalculatedExpr("approx(sin(90))", .{ .float = 1 });

    try cli.runCommand(":rad");
    try cli.expectCalculatedExpr("approx(sin(pi/2))", .{ .float = 1 });

    try cli.runCommand(":grad");
    try cli.expectCalculatedExpr("approx(sin(100))", .{ .float = 1 });
}
