// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");

// Imported Types
const AngleMode = @import("../state/context.zig").AngleMode;
const NumericMode = @import("../state/context.zig").NumericMode;

test "commands | unknown command" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    // default case
    try cli.runCommand(":anunknowncommand");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.unknown_command, cli.session.ledger.items.items[0].message_id);
}

test "commands | numerical modes" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    // default case
    if (cli.session.context().numeric.mode != .exact) return error.UnexpectedDefaultMode;

    try cli.runCommand(":approx");

    if (cli.session.context().numeric.mode != .approx) return error.UnexpectedMode;

    try cli.runCommand(":exact");

    if (cli.session.context().numeric.mode != .exact) return error.UnexpectedMode;
}

test "commands | angle modes" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    // default case
    if (cli.session.context().angle.mode != .radians) return error.UnexpectedDefaultMode;

    try cli.runCommand(":deg");

    if (cli.session.context().angle.mode != .degrees) return error.UnexpectedMode;

    try cli.runCommand(":rad");

    if (cli.session.context().angle.mode != .radians) return error.UnexpectedMode;

    try cli.runCommand(":grad");

    if (cli.session.context().angle.mode != .gradians) return error.UnexpectedMode;
}

test "commands | context" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":ctx");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.context_status, cli.session.ledger.items.items[0].message_id);
}

test "commands | evaluation" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":eval");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.usage_eval, cli.session.ledger.items.items[0].message_id);

    try cli.runCommand(":eval 1+2");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.eval_view, cli.session.ledger.items.items[0].message_id);
}

test "commands | ast" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":ast");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.usage_ast, cli.session.ledger.items.items[0].message_id);

    try cli.runCommand(":ast 1+2");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.ast_view, cli.session.ledger.items.items[0].message_id);
}

test "commands | tokens" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.runCommand(":tokens");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.usage_token, cli.session.ledger.items.items[0].message_id);

    try cli.runCommand(":tokens 1+2");

    try std.testing.expect(!cli.session.ledger.isEmpty());
    try std.testing.expectEqual(.token_view, cli.session.ledger.items.items[0].message_id);
}
