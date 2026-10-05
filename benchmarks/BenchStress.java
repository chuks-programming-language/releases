// ============================================================
// JAVA PERFORMANCE BENCHMARK SUITE
// All times in milliseconds
// ============================================================

import java.util.*;

public class BenchStress {

    static long fib(int n) {
        long a = 0, b = 1;
        for (int i = 0; i < n; i++) {
            long tmp = a + b;
            a = b;
            b = tmp;
        }
        return a;
    }

    static long matmulSim(int size) {
        long sum = 0;
        for (int i = 0; i < size; i++) {
            for (int j = 0; j < size; j++) {
                for (int k = 0; k < size; k++) {
                    sum = sum + (i * k) - (j * k) + 1;
                }
            }
        }
        return sum;
    }

    static int countPrimes(int limit) {
        int count = 0;
        for (int n = 2; n < limit; n++) {
            boolean isPrime = true;
            for (int d = 2; d * d <= n; d++) {
                if (n % d == 0) {
                    isPrime = false;
                    break;
                }
            }
            if (isPrime) count++;
        }
        return count;
    }

    static long arrayStress(int n) {
        ArrayList<Long> arr = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            arr.add((long) i * i);
        }
        long sum = 0;
        for (int i = 0; i < arr.size(); i++) {
            sum += arr.get(i);
        }
        return sum;
    }

    static long mapStress(int n) {
        HashMap<String, Long> m = new HashMap<>();
        for (int i = 0; i < n; i++) {
            m.put("key", (long) i * i);
        }
        long sum = 0;
        for (String key : m.keySet()) {
            sum += m.get(key);
        }
        return sum;
    }

    static class Vector {
        long x, y;
        Vector(long x, long y) { this.x = x; this.y = y; }
        Vector add(Vector other) {
            return new Vector(this.x + other.x, this.y + other.y);
        }
        long magnitudeSquared() {
            return this.x * this.x + this.y * this.y;
        }
    }

    static long oopStress(int n) {
        long total = 0;
        for (int i = 0; i < n; i++) {
            Vector v1 = new Vector(i, i + 1);
            Vector v2 = new Vector(i + 2, i + 3);
            Vector v3 = v1.add(v2);
            total += v3.magnitudeSquared();
        }
        return total;
    }

    static class Shape {
        String name;
        Shape(String name) { this.name = name; }
        long area() { return 0; }
    }

    static class Rectangle extends Shape {
        long w, h;
        Rectangle(long w, long h) {
            super("rect");
            this.w = w;
            this.h = h;
        }
        @Override long area() { return w * h; }
    }

    static long inheritanceStress(int n) {
        long total = 0;
        for (int i = 0; i < n; i++) {
            Rectangle r = new Rectangle(i, i + 1);
            total += r.area();
        }
        return total;
    }

    interface Counter { int call(); }

    static Counter makeCounter() {
        final int[] count = {0};
        return () -> { count[0]++; return count[0]; };
    }

    static int closureStress(int n) {
        Counter counter = makeCounter();
        int result = 0;
        for (int i = 0; i < n; i++) {
            result = counter.call();
        }
        return result;
    }

    static int stringStress(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append("x");
        }
        return sb.length();
    }

    static int fibRecursive(int n) {
        if (n <= 1) return n;
        return fibRecursive(n - 1) + fibRecursive(n - 2);
    }

    public static void main(String[] args) {
        // Warmup
        fib(1000); matmulSim(10); countPrimes(100);
        oopStress(100); inheritanceStress(100);
        closureStress(100); fibRecursive(10);

        System.out.println("=== JAVA PERFORMANCE BENCHMARK SUITE ===");

        long t0 = System.currentTimeMillis();
        fib(1000000);
        long t1 = System.currentTimeMillis();
        System.out.println("1_fib_iter_1M");
        System.out.println(t1 - t0);

        long t2 = System.currentTimeMillis();
        matmulSim(100);
        long t3 = System.currentTimeMillis();
        System.out.println("2_nested_loops_1M");
        System.out.println(t3 - t2);

        long t4 = System.currentTimeMillis();
        countPrimes(50000);
        long t5 = System.currentTimeMillis();
        System.out.println("3_primes_50K");
        System.out.println(t5 - t4);

        long t6 = System.currentTimeMillis();
        arrayStress(100000);
        long t7 = System.currentTimeMillis();
        System.out.println("4_array_100K");
        System.out.println(t7 - t6);

        long t8 = System.currentTimeMillis();
        mapStress(50000);
        long t9 = System.currentTimeMillis();
        System.out.println("5_map_50K");
        System.out.println(t9 - t8);

        long t10 = System.currentTimeMillis();
        oopStress(100000);
        long t11 = System.currentTimeMillis();
        System.out.println("6_oop_100K");
        System.out.println(t11 - t10);

        long t12 = System.currentTimeMillis();
        inheritanceStress(100000);
        long t13 = System.currentTimeMillis();
        System.out.println("7_inherit_100K");
        System.out.println(t13 - t12);

        long t14 = System.currentTimeMillis();
        closureStress(1000000);
        long t15 = System.currentTimeMillis();
        System.out.println("8_closure_1M");
        System.out.println(t15 - t14);

        long t16 = System.currentTimeMillis();
        stringStress(10000);
        long t17 = System.currentTimeMillis();
        System.out.println("9_string_10K");
        System.out.println(t17 - t16);

        long t18 = System.currentTimeMillis();
        fibRecursive(30);
        long t19 = System.currentTimeMillis();
        System.out.println("10_fib_rec_30");
        System.out.println(t19 - t18);

        System.out.println("TOTAL");
        System.out.println(t19 - t0);
    }
}
