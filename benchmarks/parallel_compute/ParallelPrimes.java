import java.util.concurrent.*;

public class ParallelPrimes {
    static boolean isPrime(int n) {
        if (n < 2) return false;
        if (n < 4) return true;
        if (n % 2 == 0 || n % 3 == 0) return false;
        for (int i = 5; i * i <= n; i += 6) {
            if (n % i == 0 || n % (i + 2) == 0) return false;
        }
        return true;
    }

    static int countPrimesRange(int start, int end) {
        int count = 0;
        int i = start;
        if (i % 2 == 0) i++;
        for (; i < end; i += 2) {
            if (isPrime(i)) count++;
        }
        if (start <= 2 && end > 2) count++;
        return count;
    }

    public static void main(String[] args) throws Exception {
        int N = 5_000_000;
        int WORKERS = 4;
        int chunkSize = N / WORKERS;

        // Sequential
        long seqStart = System.currentTimeMillis();
        int seqCount = countPrimesRange(0, N);
        long seqMs = System.currentTimeMillis() - seqStart;

        // Parallel (4 threads)
        long parStart = System.currentTimeMillis();
        ExecutorService pool = Executors.newFixedThreadPool(WORKERS);
        Future<Integer>[] futures = new Future[WORKERS];
        for (int w = 0; w < WORKERS; w++) {
            final int s = w * chunkSize;
            final int e = (w == WORKERS - 1) ? N : s + chunkSize;
            futures[w] = pool.submit(() -> countPrimesRange(s, e));
        }
        int parCount = 0;
        for (Future<Integer> f : futures) {
            parCount += f.get();
        }
        pool.shutdown();
        long parMs = System.currentTimeMillis() - parStart;

        System.out.printf("Java Parallel Prime Count (N=%d)%n", N);
        System.out.printf("Sequential: %d primes in %dms%n", seqCount, seqMs);
        System.out.printf("Parallel:   %d primes in %dms%n", parCount, parMs);
        if (parMs > 0) {
            System.out.printf("Speedup:    %dx%n", seqMs / parMs);
        }
    }
}
