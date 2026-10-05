public class FibWarm {
    static int fib(int n) {
        if (n <= 1) return n;
        return fib(n - 1) + fib(n - 2);
    }
    public static void main(String[] args) {
        int iters = 12;
        long[] times = new long[iters];
        long sink = 0;
        for (int i = 0; i < iters; i++) {
            long t0 = System.nanoTime();
            sink += fib(36);
            times[i] = (System.nanoTime() - t0) / 1_000_000;
        }
        long minV = Long.MAX_VALUE;
        long sum = 0;
        for (int i = 3; i < iters; i++) {
            if (times[i] < minV) minV = times[i];
            sum += times[i];
        }
        double mean = (double) sum / (iters - 3);
        System.out.println("min=" + minV + " mean=" + mean + " sink=" + sink);
    }
}
