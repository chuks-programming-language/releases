const std = @import("std");

fn nowNs() u64 {
    var ts: std.c.timespec = undefined;
    _ = std.c.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

const TreeNode = struct {
    left: ?*TreeNode,
    right: ?*TreeNode,
    value: i64,

    fn check(self: *TreeNode) i64 {
        if (self.left == null) return self.value;
        return self.value + self.left.?.check() - self.right.?.check();
    }
};

fn buildTree(alloc: std.mem.Allocator, depth: i64) *TreeNode {
    const node = alloc.create(TreeNode) catch unreachable;
    if (depth == 0) {
        node.* = .{ .left = null, .right = null, .value = 1 };
        return node;
    }
    node.* = .{
        .left = buildTree(alloc, depth - 1),
        .right = buildTree(alloc, depth - 1),
        .value = depth,
    };
    return node;
}

fn runOnce(alloc: std.mem.Allocator) i64 {
    const c = buildTree(alloc, 16).check();
    var sum: i64 = 0;
    var k: usize = 0;
    while (k < 1000) : (k += 1) {
        sum += buildTree(alloc, 10).check();
    }
    return c + sum;
}

pub fn main() void {
    const iters: usize = 12;
    var times: [12]u64 = undefined;
    var sink: i64 = 0;
    var i: usize = 0;
    while (i < iters) : (i += 1) {
        var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
        const t0 = nowNs();
        sink += runOnce(arena.allocator());
        times[i] = (nowNs() - t0) / 1_000_000;
        arena.deinit();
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
