// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const tcl = @import("../controller/testcli.zig");
const make = @import("../ast/expr_builder.zig");

// Imported Types
// none

test "trigonometry | zero evaluations" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    try cli.expectCalculatedExpr("sin(0)", .{ .integer = 0 });
    try cli.expectCalculatedExpr("cos(0)", .{ .integer = 1 });
    try cli.expectCalculatedExpr("tan(0)", .{ .integer = 0 });
}

test "trigonometry | opposite angles identities" {
    var cli = tcl.TestCli.init();
    defer cli.deinit();

    // sin(-θ) = -sin(θ)
    try cli.expectCalculatedExpr(
        "sin(-x)",
        try make.negate(
            cli.scratch_arena.allocator(),
            try make.call1(
                cli.scratch_arena.allocator(),
                "sin",
                make.symbol("x"),
            ),
        ),
    );

    // cos(-θ) = cos(θ)
    try cli.expectCalculatedExpr(
        "cos(-x)",
        try make.call1(
            cli.scratch_arena.allocator(),
            "cos",
            make.symbol("x"),
        ),
    );

    // tan(-θ) = -tan(θ)
    try cli.expectCalculatedExpr(
        "tan(-x)",
        try make.negate(
            cli.scratch_arena.allocator(),
            try make.call1(
                cli.scratch_arena.allocator(),
                "tan",
                make.symbol("x"),
            ),
        ),
    );
}
