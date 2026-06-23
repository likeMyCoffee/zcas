// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const base = @import("controller.zig");

// Imported Types
const Session = @import("../state/context.zig").Session;

pub const Cli = struct {
    session: Session,
    scratch_arena: std.heap.ArenaAllocator,
    stdout: *std.Io.Writer,

    pub fn init(stdout: *std.Io.Writer) Cli {
        return .{
            .session = Session.init(std.heap.page_allocator),
            .scratch_arena = std.heap.ArenaAllocator.init(std.heap.page_allocator),
            .stdout = stdout,
        };
    }

    pub fn deinit(self: *Cli) void {
        self.scratch_arena.deinit();
        self.session.deinit();
    }

    pub fn printPrompt(self: *Cli) base.ControllerError!void {
        try self.stdout.print("\n> ", .{});
        try self.stdout.flush();
    }

    pub fn runLine(
        self: *Cli,
        line: []const u8,
    ) base.ControllerError!base.LineResult {
        _ = self.scratch_arena.reset(.retain_capacity);

        return try base.runLineWithSession(
            &self.session,
            self.scratch_arena.allocator(),
            self.stdout,
            line,
        );
    }
};
