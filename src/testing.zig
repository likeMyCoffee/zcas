// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

test {
    _ = @import("tests/lexer_test.zig");
    _ = @import("tests/parser_test.zig");
    _ = @import("tests/arithmetic_test.zig");
    _ = @import("tests/division_test.zig");
    _ = @import("tests/exponent_test.zig");
    _ = @import("tests/rational_test.zig");
    _ = @import("tests/builtin_funcs_test.zig");
    _ = @import("tests/trig_test.zig");
    _ = @import("tests/mode_test.zig");
    _ = @import("tests/cli_command_test.zig");
}
