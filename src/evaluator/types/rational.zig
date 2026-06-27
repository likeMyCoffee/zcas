// ZCAS - Scientific Calculator
// Copyright (C) 2026 Willem Bermon

// System Imports
const std = @import("std");

// Imports
// none

// Imported Types
// none

pub const RationalError = error{
    DivideByZero,
    IntegerOverflow,
    ExponentNotInteger,
};

pub const Rational = struct {
    num: i64,
    den: i64, // always > 0

    pub fn init(num: i64, den: i64) RationalError!Rational {
        if (den == 0) return error.DivideByZero;

        var n = num;
        var d = den;

        if (d < 0) {
            n = try neg(n);
            d = try neg(d);
        }

        const g = gcdAbs(n, d);
        return .{
            .num = @divTrunc(n, g),
            .den = @divTrunc(d, g),
        };
    }

    pub fn format(self: Rational, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.print("{d}/{d}", .{ self.num, self.den });
    }

    pub fn fromInt(x: i64) Rational {
        return .{ .num = x, .den = 1 };
    }

    pub fn add(a: Rational, b: Rational) RationalError!Rational {
        return init(
            try addChecked(
                try mulChecked(a.num, b.den),
                try mulChecked(b.num, a.den),
            ),
            try mulChecked(a.den, b.den),
        );
    }

    pub fn sub(a: Rational, b: Rational) RationalError!Rational {
        return a.add(try b.negate());
    }

    pub fn mul(a: Rational, b: Rational) RationalError!Rational {
        return init(
            try mulChecked(a.num, b.num),
            try mulChecked(a.den, b.den),
        );
    }

    pub fn div(a: Rational, b: Rational) RationalError!Rational {
        if (b.num == 0) return error.DivideByZero;
        return init(
            try mulChecked(a.num, b.den),
            try mulChecked(a.den, b.num),
        );
    }

    pub fn negate(a: Rational) RationalError!Rational {
        return .{ .num = try neg(a.num), .den = a.den };
    }

    pub fn powInt(a: Rational, exp: i64) RationalError!Rational {
        if (exp == 0) return fromInt(1);

        if (exp < 0) {
            if (a.num == 0) return error.DivideByZero;
            const p = try powInt(a, try neg(exp));
            return init(p.den, p.num);
        }

        var result = fromInt(1);
        var base = a;
        var e = exp;

        while (e > 0) {
            if (@rem(e, 2) != 0) result = try result.mul(base);
            e = @divTrunc(e, 2);
            if (e > 0) base = try base.mul(base);
        }

        return result;
    }
};

fn gcdAbs(a_: i64, b_: i64) i64 {
    var a: u64 = absToU64(a_);
    var b: u64 = absToU64(b_);

    while (b != 0) {
        const r = a % b;
        a = b;
        b = r;
    }

    return @intCast(a);
}

fn absToU64(x: i64) u64 {
    if (x >= 0) return @intCast(x);
    return @as(u64, @intCast(-(x + 1))) + 1;
}

fn addChecked(a: i64, b: i64) RationalError!i64 {
    const r = @addWithOverflow(a, b);
    if (r[1] != 0) return error.IntegerOverflow;
    return r[0];
}

fn mulChecked(a: i64, b: i64) RationalError!i64 {
    const r = @mulWithOverflow(a, b);
    if (r[1] != 0) return error.IntegerOverflow;
    return r[0];
}

fn neg(a: i64) RationalError!i64 {
    if (a == std.math.minInt(i64)) return error.IntegerOverflow;
    return -a;
}
