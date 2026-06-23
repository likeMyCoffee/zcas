// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const base = @import("controller.zig");
const ast = @import("../ast/expr.zig");
const cmd = @import("../commands/command.zig");

// Imported Types
const Session = @import("../state/context.zig").Session;
const EvalContext = @import("../state/context.zig").EvalContext;

pub const TestCli = struct {
    session: Session,
    scratch_arena: std.heap.ArenaAllocator,
    output: std.Io.Writer.Allocating,

    pub fn init() TestCli {
        return .{
            .session = Session.init(std.testing.allocator),
            .scratch_arena = std.heap.ArenaAllocator.init(std.testing.allocator),
            .output = .init(std.testing.allocator),
        };
    }

    pub fn deinit(self: *TestCli) void {
        self.output.deinit();
        self.scratch_arena.deinit();
        self.session.deinit();
    }

    pub fn clearOutput(self: *TestCli) void {
        self.output.clearRetainingCapacity();
    }

    pub fn runLine(self: *TestCli, line: []const u8) base.ControllerError!base.LineResult {
        _ = self.scratch_arena.reset(.retain_capacity);
        self.clearOutput();

        return try base.runLineWithSession(
            &self.session,
            self.scratch_arena.allocator(),
            &self.output.writer,
            line,
        );
    }

    pub fn runCommand(self: *TestCli, line: []const u8) !void {
        const result = try self.runLine(line);

        switch (result) {
            .continue_running => {},
            .quit => return error.UnexpectedQuit,
        }
    }

    pub fn expectNumericMode(
        self: *TestCli,
        expected: EvalContext.NumericMode,
    ) !void {
        try std.testing.expectEqual(expected, self.session.context.numeric.mode);
    }

    pub fn expectAngleMode(
        self: *TestCli,
        expected: EvalContext.AngleMode,
    ) !void {
        try std.testing.expectEqual(expected, self.session.context.angle.mode);
    }

    pub fn expectOutput(
        self: *TestCli,
        line: []const u8,
        expected: []const u8,
    ) !void {
        _ = try self.runLine(line);
        try std.testing.expectEqualStrings(expected, self.output.written());
    }

    pub fn expectCalculatedExpr(
        self: *TestCli,
        line: []const u8,
        expected: ast.Expr,
    ) !void {
        const result = try base.calculate(
            &self.session,
            self.scratch_arena.allocator(),
            line,
        );

        try ast.expectEqualExpr(expected, result);
    }
};
