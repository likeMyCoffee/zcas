// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
const lgr = @import("../state/ledger.zig");

// Imported Types
// none

pub const Session = struct {
    allocator: std.mem.Allocator,
    // variables: SymbolTable,

    numeric: NumericContext,
    angle: AngleContext,
    print: PrintContext,

    ledger: lgr.Ledger,

    pub fn init(allocator: std.mem.Allocator) Session {
        return .{
            .allocator = allocator,
            .numeric = .{ .mode = .exact },
            .angle = .{ .mode = .radians },
            .print = .{ .significant_digits = 5, .base = .decimal },
            .ledger = lgr.Ledger.init(allocator),
        };
    }

    pub fn deinit(self: *Session) void {
        self.ledger.deinit();
    }

    pub fn context(self: *Session) EvalContext {
        return .{
            .session = self,
            .numeric = self.numeric,
            .angle = self.angle,
            .print = self.print,
        };
    }
};

pub const EvalContext = struct {
    session: *Session,

    numeric: NumericContext,
    angle: AngleContext,
    print: PrintContext,
};

pub const NumericContext = struct {
    mode: NumericMode = .exact,
};

pub const AngleContext = struct {
    mode: AngleMode = .radians,
};

pub const PrintContext = struct {
    culture: Culture = .en,
    significant_digits: usize = 5,
    base: IntBase = .decimal,
};

pub const Culture = enum { en };
pub const NumericMode = enum { exact, approx };
pub const AngleMode = enum { radians, degrees, gradians };
pub const IntBase = enum { decimal, binary, octal, hex };
