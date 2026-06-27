// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");
const cmd_tkn = @import("../commands/token_cmd.zig");
const cmd_ast = @import("../commands/ast_cmd.zig");

// Imported Types
const EvalContext = @import("../state/context.zig").EvalContext;
const NumericMode = @import("../state/context.zig").NumericMode;
const AngleMode = @import("../state/context.zig").AngleMode;

pub const CommandError =
    std.Io.Writer.Error ||
    std.fmt.ParseIntError ||
    std.fmt.ParseFloatError ||
    cmd_tkn.TokenCommandError ||
    cmd_ast.ASTCommandError ||
    error{
        InvalidNumericalMode,
        InvalidAngleMode,
    };

pub const Result = enum {
    handled,
    quit,
};

pub fn handle(
    context: *EvalContext,
    allocator: std.mem.Allocator,
    line: []const u8,
) CommandError!Result {
    const ledger = &context.session.ledger;

    if (std.mem.eql(u8, line, ":quit") or
        std.mem.eql(u8, line, ":exit"))
    {
        return .quit;
    }

    if (commandArg(line, ":ctx")) |_| {
        return try handleContext(context);
    }

    if (commandArg(line, ":nummode")) |_| {
        return try handleNumMode(context);
    }

    if (commandArg(line, ":anglemode")) |_| {
        return try handleAngleMode(context);
    }

    if (commandArg(line, ":exact")) |_| {
        return try handleSetNumMode(context, .exact);
    }

    if (commandArg(line, ":approx")) |_| {
        return try handleSetNumMode(context, .approx);
    }

    if (commandArg(line, ":deg")) |_| {
        return try handleSetAngleMode(context, .degrees);
    }

    if (commandArg(line, ":rad")) |_| {
        return try handleSetAngleMode(context, .radians);
    }

    if (commandArg(line, ":grad")) |_| {
        return try handleSetAngleMode(context, .gradians);
    }

    if (commandArg(line, ":precision")) |input| {
        return try handlePrecision(context, input);
    }

    if (commandArg(line, ":tokens")) |input| {
        return try handleTokens(allocator, input, ledger);
    }

    if (commandArg(line, ":ast")) |input| {
        return try handleAST(allocator, input, ledger);
    }

    if (commandArg(line, ":eval")) |input| {
        return try handleEval(context, allocator, input);
    }

    if (commandArg(line, ":help")) |_| {
        return try handleHelp(context);
    }

    try context.session.ledger.reportUnknownCommand(line);

    return .handled;
}

fn handleNumMode(context: *EvalContext) CommandError!Result {
    const session = context.session;

    try session.ledger.reportNumericMode(session.numeric.mode);
    return .handled;
}

fn handleAngleMode(context: *EvalContext) CommandError!Result {
    const session = context.session;

    try session.ledger.reportAngleMode(session.angle.mode);
    return .handled;
}

fn handleSetNumMode(context: *EvalContext, mode: NumericMode) CommandError!Result {
    const session = context.session;

    session.numeric.mode = mode;

    try session.ledger.reportNumericModeChange(mode);

    return .handled;
}

fn handleSetAngleMode(context: *EvalContext, mode: AngleMode) CommandError!Result {
    const session = context.session;

    session.angle.mode = mode;

    try session.ledger.reportAngleModeChange(mode);

    return .handled;
}

fn handlePrecision(context: *EvalContext, input: []const u8) CommandError!Result {
    if (input.len == 0) {
        try context.session.ledger.reportPrecisionUsage();
        return .handled;
    }

    const session = context.session;

    session.print.significant_digits = try std.fmt.parseInt(usize, input, 10);

    try session.ledger.reportPrecisionChange(session.print.significant_digits);

    return .handled;
}

fn handleContext(context: *EvalContext) CommandError!Result {
    const session = context.session;

    try session.ledger.reportContext(session.context());

    return .handled;
}

fn handleTokens(allocator: std.mem.Allocator, input: []const u8, ledger: *lgr.Ledger) CommandError!Result {
    if (input.len == 0) {
        try ledger.reportTokenUsage();
        return .handled;
    }

    const tokens = &(try cmd_tkn.collectTokens(allocator, input, ledger));

    try ledger.reportTokens(tokens);

    return .handled;
}

fn handleAST(allocator: std.mem.Allocator, input: []const u8, ledger: *lgr.Ledger) CommandError!Result {
    if (input.len == 0) {
        try ledger.reportASTUsage();
        return .handled;
    }

    const expr = try cmd_ast.collectExpressions(allocator, input, ledger);

    try ledger.reportAST(expr);

    return .handled;
}

fn handleEval(context: *EvalContext, allocator: std.mem.Allocator, input: []const u8) CommandError!Result {
    if (input.len == 0) {
        try context.session.ledger.reportEvalUsage();
        return .handled;
    }

    const ledger = &context.session.ledger;
    const expr = try cmd_ast.collectExpressions(allocator, input, ledger);

    try ledger.reportEval(context, allocator, expr);

    return .handled;
}

fn handleHelp(context: *EvalContext) CommandError!Result {
    try context.session.ledger.reportHelp();

    return .handled;
}

fn commandArg(line: []const u8, cmd: []const u8) ?[]const u8 {
    if (!std.mem.startsWith(u8, line, cmd)) return null;
    if (line.len == cmd.len) return "";

    const c = line[cmd.len];
    if (c != ' ' and c != '\t') return null;

    return std.mem.trim(u8, line[cmd.len..], " \t\r\n");
}
