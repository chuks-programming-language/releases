public class MatrixWarm {
    static int runOnce(int N) {
        int[] A = new int[N*N];
        int[] B = new int[N*N];
        int[] C = new int[N*N];
        for (int i = 0; i < N*N; i++) {
            A[i] = i % 100;
            B[i] = (i*3 + 7) % 100;
        }
        for (int i = 0; i < N; i++) {
            for (int j = 0; j < N; j++) {
                int sum = 0;
                for (int k = 0; k < N; k++) {
                    sum += A[i*N + k] * B[k*N + j];
                }
                C[i*N + j] = sum;
            }
        }
        int checksum = 0;
        for (int i = 0; i < N; i++) checksum += C[i*N + i];
        return checksum;
    }
    public static void main(String[] args) {
        int iters = 12;
        long[] times = new long[iters];
        long sink = 0;
        for (int i = 0; i < iters; i++) {
            long t0 = System.nanoTime();
            sink += runOnce(200);
            times[i] = (System.nanoTime() - t0) / 1_000_000;
        }
        long minV = Long.MAX_VALUE; long sum = 0;
        for (int i = 3; i < iters; i++) {
            if (times[i] < minV) minV = times[i];
            sum += times[i];
        }
        double mean = (double) sum / (iters - 3);
        System.out.println("min=" + minV + " mean=" + mean + " sink=" + sink);
    }
}
