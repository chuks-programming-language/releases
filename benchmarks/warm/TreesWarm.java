public class TreesWarm {
    static class TreeNode {
        TreeNode left, right;
        int value;
        TreeNode(int v) { value = v; }
        int check() {
            if (left == null) return value;
            return value + left.check() - right.check();
        }
    }
    static TreeNode buildTree(int depth) {
        TreeNode n = new TreeNode(depth == 0 ? 1 : depth);
        if (depth > 0) { n.left = buildTree(depth-1); n.right = buildTree(depth-1); }
        return n;
    }
    static int runOnce() {
        int c = buildTree(16).check();
        int sum = 0;
        for (int i = 0; i < 1000; i++) sum += buildTree(10).check();
        return c + sum;
    }
    public static void main(String[] args) {
        int iters = 12;
        long[] times = new long[iters];
        long sink = 0;
        for (int i = 0; i < iters; i++) {
            long t0 = System.nanoTime();
            sink += runOnce();
            times[i] = (System.nanoTime() - t0) / 1_000_000;
        }
        long minV = Long.MAX_VALUE; long sum = 0;
        for (int i = 3; i < iters; i++) { if (times[i] < minV) minV = times[i]; sum += times[i]; }
        double mean = (double) sum / (iters - 3);
        System.out.println("min=" + minV + " mean=" + mean + " sink=" + sink);
    }
}
