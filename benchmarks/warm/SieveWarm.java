public class SieveWarm {
    static int runOnce(int N) {
        boolean[] sieve = new boolean[N];
        for (int i = 0; i < N; i++) sieve[i] = true;
        sieve[0] = false; sieve[1] = false;
        for (int i = 2; i*i < N; i++) {
            if (sieve[i]) {
                for (int j = i*i; j < N; j += i) sieve[j] = false;
            }
        }
        int count = 0;
        for (int k = 0; k < N; k++) if (sieve[k]) count++;
        return count;
    }
    public static void main(String[] args) {
        int iters = 12;
        long[] times = new long[iters];
        long sink = 0;
        for (int i = 0; i < iters; i++) {
            long t0 = System.nanoTime();
            sink += runOnce(1000000);
            times[i] = (System.nanoTime() - t0) / 1_000_000;
        }
        long minV = Long.MAX_VALUE; long sum = 0;
        for (int i = 3; i < iters; i++) { if (times[i] < minV) minV = times[i]; sum += times[i]; }
        double mean = (double) sum / (iters - 3);
        System.out.println("min=" + minV + " mean=" + mean + " sink=" + sink);
    }
}
