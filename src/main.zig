// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon
// Licensed under GPLv3. See LICENSE for details.

// System Imports
const std = @import("std");

// Imports
const cli = @import("controller/cli.zig");

// Imported Types
// none

pub fn main() !void {
    var threaded: std.Io.Threaded = .init_single_threaded;
    const io = threaded.io();

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writerStreaming(io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    var stdin_buffer: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().readerStreaming(io, &stdin_buffer);
    const stdin = &stdin_reader.interface;

    try run(stdin, stdout);
}

fn run(
    stdin: *std.Io.Reader,
    stdout: *std.Io.Writer,
) !void {
    var zcli = cli.Cli.init(stdout);
    defer zcli.deinit();

    try stdout.print("Welcome to zcas. Press exit or quit to leave. :help for help.\n", .{});

    while (true) {
        try zcli.printPrompt();

        const line_opt = try stdin.takeDelimiter('\n');
        const line = line_opt orelse break;

        switch (try zcli.runLine(line)) {
            .continue_running => {},
            .quit => break,
        }

        try stdout.flush();
    }
}
