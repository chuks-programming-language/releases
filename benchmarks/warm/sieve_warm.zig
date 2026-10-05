const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

fn runOnce(alloc: std.mem.Allocator, n: usize) i64 {
    const sieve = alloc.alloc(bool, n) catch unreachable;
    defer alloc.free(sieve);
    var i: usize = 0;
    while (i < n) : (i += 1) sieve[i] = true;
    sieve[0] = false;
    sieve[1] = false;
    i = 2;
    while (i * i < n) : (i += 1) {
        if (sieve[i]) {
            var j: usize = i * i;
            while (j < n) : (j += i) {
                sieve[j] = false;
            }
        }
    }
    var count: i64 = 0;
    i = 0;
    while (i < n) : (i += 1) {
        if (sieve[i]) count += 1;
    }
    return count;
}

pub fn main() void {
    const alloc = std.heap.page_allocator;
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: i64 = 0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        const t0 = nowNs();
        sink += runOnce(alloc, 1000000);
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
