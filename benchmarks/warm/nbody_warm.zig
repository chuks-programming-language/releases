const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

fn runOnce(steps: usize) f64 {
    const n: usize = 5;
    var x = [_]f64{ 0.0, 4.841431, 8.343367, 12.894369, 15.379697 };
    var y = [_]f64{ 0.0, -1.160320, 4.124799, -15.201544, -25.632172 };
    var z = [_]f64{ 0.0, -0.103860, -0.403093, -0.223581, 0.179258 };
    var vx = [_]f64{ 0.0, 0.001660, 0.007699, 0.002965, 0.002681 };
    var vy = [_]f64{ 0.0, 0.007699, 0.006286, 0.002378, 0.001628 };
    var vz = [_]f64{ 0.0, -0.000069, -0.000169, -0.000030, -0.000015 };
    const mass = [_]f64{ 39.478418, 0.037694, 0.011287, 0.001724, 0.000203 };
    const dt: f64 = 0.01;
    var s: usize = 0;
    while (s < steps) : (s += 1) {
        var i: usize = 0;
        while (i < n) : (i += 1) {
            var j: usize = i + 1;
            while (j < n) : (j += 1) {
                const dx = x[i] - x[j];
                const dy = y[i] - y[j];
                const dz = z[i] - z[j];
                const dist2 = dx * dx + dy * dy + dz * dz;
                const mag = dt / (dist2 * 100.0 + 0.001);
                const fx = dx * mag;
                const fy = dy * mag;
                const fz = dz * mag;
                vx[i] -= fx * mass[j];
                vy[i] -= fy * mass[j];
                vz[i] -= fz * mass[j];
                vx[j] += fx * mass[i];
                vy[j] += fy * mass[i];
                vz[j] += fz * mass[i];
            }
        }
        var p: usize = 0;
        while (p < n) : (p += 1) {
            x[p] += dt * vx[p];
            y[p] += dt * vy[p];
            z[p] += dt * vz[p];
        }
    }
    var energy: f64 = 0.0;
    var i: usize = 0;
    while (i < n) : (i += 1) {
        energy += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
    }
    return energy;
}

pub fn main() void {
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: f64 = 0.0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        const t0 = nowNs();
        sink += runOnce(500000);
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
