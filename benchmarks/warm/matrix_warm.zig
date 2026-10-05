const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

fn runOnce(alloc: std.mem.Allocator, n: usize) i64 {
    const a = alloc.alloc(i64, n * n) catch unreachable;
    defer alloc.free(a);
    const b = alloc.alloc(i64, n * n) catch unreachable;
    defer alloc.free(b);
    const c = alloc.alloc(i64, n * n) catch unreachable;
    defer alloc.free(c);
    var i: usize = 0;
    while (i < n * n) : (i += 1) {
        a[i] = @as(i64, @intCast(i % 100));
        b[i] = @as(i64, @intCast((i * 3 + 7) % 100));
    }
    i = 0;
    while (i < n) : (i += 1) {
        var j: usize = 0;
        while (j < n) : (j += 1) {
            var s: i64 = 0;
            var k: usize = 0;
            while (k < n) : (k += 1) {
                s += a[i * n + k] * b[k * n + j];
            }
            c[i * n + j] = s;
        }
    }
    var checksum: i64 = 0;
    i = 0;
    while (i < n) : (i += 1) {
        checksum += c[i * n + i];
    }
    return checksum;
}

pub fn main() void {
    const alloc = std.heap.page_allocator;
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: i64 = 0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        const t0 = nowNs();
        sink += runOnce(alloc, 200);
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
