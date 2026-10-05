const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

fn fib(n: i64) i64 {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

pub fn main() void {
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: i64 = 0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        var n: i64 = 36;
        asm volatile (""
            : [n] "+r" (n),
        );
        const t0 = nowNs();
        sink += fib(n);
        times[i] = (nowNs() - t0) / 1_000_000;
    }
    var minV: u64 = std.math.maxInt(u64);
    var sum: u64 = 0;
    i = 3;
    while (i < iters) : (i += 1) {
        if (times[i] < minV) minV = times[i];
        sum += times[i];
    }
    const mean: f64 = @as(f64, @floatFromInt(sum)) / @as(f64, @floatFromInt(iters - 3));
    std.debug.print("min={d} mean={d} sink={d}\n", .{ minV, mean, sink });
}
