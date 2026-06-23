// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const psr = @import("../parser/parser.zig");
const evl = @import("../evaluator/evaluator.zig");
const cmd = @import("../commands/command.zig");
const prn = @import("../presentation/printer.zig");

// Imported Types
const Session = @import("../state/context.zig").Session;
const Expr = @import("../ast/expr.zig").Expr;

var handled_error = false;

pub const ControllerError =
    psr.ParserError ||
    evl.EvalError ||
    cmd.CommandError ||
    error{
        ReadFailed,
        StreamTooLong,
        WriteFailed,
    };

pub const LineResult = enum {
    continue_running,
    quit,
};

pub fn runLineWithSession(
    session: *Session,
    allocator: std.mem.Allocator,
    stdout: *std.Io.Writer,
    line: []const u8,
) ControllerError!LineResult {
    session.ledger.clear();

    var context = session.context();
    const trimmed = std.mem.trim(u8, line, " \t\r\n");

    const printer = prn.Printer.init(context.print);

    const ledger = &session.ledger;

    if (trimmed.len == 0) return .continue_running;

    if (trimmed[0] == ':') {
        const command_result = try cmd.handle(
            &context,
            allocator,
            trimmed,
        );

        if (!session.ledger.isEmpty()) {
            try printer.printLedger(stdout, ledger, session.print.culture);
        }

        try stdout.flush();

        return switch (command_result) {
            .handled => .continue_running,
            .quit => .quit,
        };
    }

    if (std.mem.eql(u8, trimmed, "quit") or
        std.mem.eql(u8, trimmed, "exit"))
    {
        return .quit;
    }

    const expr_result = calculate(session, allocator, trimmed) catch |err| {
        if (!ledger.isEmpty()) {
            try printer.printLedger(stdout, ledger, session.print.culture);
        } else {
            try stdout.print("error: {}\n", .{err});
        }

        try stdout.flush();
        return .continue_running;
    };

    if (!ledger.isEmpty()) {
        try printer.printLedger(stdout, ledger, session.print.culture);
    }

    try printer.printString(stdout, "{s} = ", .{trimmed});
    try printer.printExpr(stdout, &expr_result, true);
    try printer.printNewline(stdout);

    try stdout.flush();
    return .continue_running;
}

pub fn calculate(session: *Session, allocator: std.mem.Allocator, input: []const u8) !Expr {
    var context = session.context();
    var parser = try psr.Parser.init(
        allocator,
        input,
        &session.ledger,
    );
    const parse = try parser.parse();
    return evl.eval(&context, allocator, parse);
}
