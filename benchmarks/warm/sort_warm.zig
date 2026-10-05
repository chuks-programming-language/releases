const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

fn quicksort(arr: []i64, lo: isize, hi: isize) void {
    if (lo >= hi) return;
    const pivot = arr[@intCast(hi)];
    var i: isize = lo;
    var j: isize = lo;
    while (j < hi) : (j += 1) {
        if (arr[@intCast(j)] <= pivot) {
            const tmp = arr[@intCast(i)];
            arr[@intCast(i)] = arr[@intCast(j)];
            arr[@intCast(j)] = tmp;
            i += 1;
        }
    }
    const tmp = arr[@intCast(i)];
    arr[@intCast(i)] = arr[@intCast(hi)];
    arr[@intCast(hi)] = tmp;
    quicksort(arr, lo, i - 1);
    quicksort(arr, i + 1, hi);
}

fn runOnce(alloc: std.mem.Allocator, n: usize) i64 {
    const arr = alloc.alloc(i64, n) catch unreachable;
    defer alloc.free(arr);
    var seed: i64 = 42;
    var i: usize = 0;
    while (i < n) : (i += 1) {
        seed = @mod(seed * 1103515245 + 12345, 2147483648);
        arr[i] = @mod(seed, 1000000);
    }
    quicksort(arr, 0, @as(isize, @intCast(n)) - 1);
    return arr[0] + arr[n - 1];
}

pub fn main() void {
    const alloc = std.heap.page_allocator;
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: i64 = 0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        const t0 = nowNs();
        sink += runOnce(alloc, 100000);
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
