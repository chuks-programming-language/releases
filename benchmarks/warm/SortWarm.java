public class SortWarm {
    static void quicksort(int[] arr, int lo, int hi) {
        if (lo >= hi) return;
        int pivot = arr[hi];
        int i = lo;
        for (int j = lo; j < hi; j++) {
            if (arr[j] <= pivot) {
                int t = arr[i]; arr[i] = arr[j]; arr[j] = t;
                i++;
            }
        }
        int t = arr[i]; arr[i] = arr[hi]; arr[hi] = t;
        quicksort(arr, lo, i-1);
        quicksort(arr, i+1, hi);
    }
    static int runOnce(int N) {
        int[] arr = new int[N];
        long seed = 42;
        for (int i = 0; i < N; i++) {
            seed = (seed*1103515245L + 12345L) % 2147483648L;
            arr[i] = (int)(seed % 1000000);
        }
        quicksort(arr, 0, N-1);
        return arr[0] + arr[N-1];
    }
    public static void main(String[] args) {
        int iters = 12;
        long[] times = new long[iters];
        long sink = 0;
        for (int i = 0; i < iters; i++) {
            long t0 = System.nanoTime();
            sink += runOnce(100000);
            times[i] = (System.nanoTime() - t0) / 1_000_000;
        }
        long minV = Long.MAX_VALUE; long sum = 0;
        for (int i = 3; i < iters; i++) { if (times[i] < minV) minV = times[i]; sum += times[i]; }
        double mean = (double) sum / (iters - 3);
        System.out.println("min=" + minV + " mean=" + mean + " sink=" + sink);
    }
}
