# Chuks Performance Benchmark Results

**Date:** Sat Oct  3 14:05:04 BST 2026
**Platform:** Darwin arm64 — Apple M5 Pro
**Tool:** hyperfine (1 warmup, 5 runs) + wrk (4t, 100c, 10s)

---

## CPU Compute Benchmarks

### Fibonacci (recursive fib(38))

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 88.0 ms[0m ± [32m  1.1 ms[0m    [User: [34m86.2 ms[0m, System: [34m1.5 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 86.5 ms[0m … [35m 89.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 88.2 ms[0m ± [32m  2.1 ms[0m    [User: [34m86.6 ms[0m, System: [34m1.2 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 85.1 ms[0m … [35m 90.7 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 72.0 ms[0m ± [32m  1.2 ms[0m    [User: [34m66.4 ms[0m, System: [34m9.9 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 71.2 ms[0m … [35m 74.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m263.3 ms[0m ± [32m  0.8 ms[0m    [User: [34m251.6 ms[0m, System: [34m11.3 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m262.3 ms[0m … [35m264.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m135.4 ms[0m ± [32m  1.2 ms[0m    [User: [34m132.9 ms[0m, System: [34m2.5 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m134.2 ms[0m … [35m136.9 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 4.540 s[0m ± [32m 0.047 s[0m    [User: [34m4.518 s[0m, System: [34m0.016 s[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 4.478 s[0m … [35m 4.607 s[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mJava[0m ran
[1;32m    1.22[0m ± [32m0.03[0m times faster than [35mChuks AOT[0m
[1;32m    1.23[0m ± [32m0.04[0m times faster than [35mGo[0m
[1;32m    1.88[0m ± [32m0.04[0m times faster than [35mBun[0m
[1;32m    3.66[0m ± [32m0.06[0m times faster than [35mNode.js[0m
[1;32m   63.04[0m ± [32m1.25[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 88.0 ± 1.1 | 86.5 | 89.2 | 1.22 ± 0.03 |
| `Go` | 88.2 ± 2.1 | 85.1 | 90.7 | 1.23 ± 0.04 |
| `Java` | 72.0 ± 1.2 | 71.2 | 74.2 | 1.00 |
| `Node.js` | 263.3 ± 0.8 | 262.3 | 264.2 | 3.66 ± 0.06 |
| `Bun` | 135.4 ± 1.2 | 134.2 | 136.9 | 1.88 ± 0.04 |
| `Python` | 4540.3 ± 46.8 | 4478.4 | 4606.6 | 63.04 ± 1.25 |

### Matrix Multiply (200×200)

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m  8.0 ms[0m ± [32m  1.8 ms[0m    [User: [34m5.9 ms[0m, System: [34m1.7 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  6.3 ms[0m … [35m 10.9 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m  5.6 ms[0m ± [32m  0.5 ms[0m    [User: [34m4.4 ms[0m, System: [34m1.0 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  4.9 ms[0m … [35m  6.3 ms[0m    [2m5 runs[0m
 
  [33mWarning[0m: Command took less than 5 ms to complete. Note that the results might be inaccurate because hyperfine can not calibrate the shell startup time much more precise than this limit. You can try to use the `-N`/`--shell=none` option to disable the shell completely.
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 25.7 ms[0m ± [32m  0.2 ms[0m    [User: [34m24.6 ms[0m, System: [34m9.7 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 25.4 ms[0m … [35m 26.0 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 81.5 ms[0m ± [32m  0.8 ms[0m    [User: [34m72.2 ms[0m, System: [34m10.5 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 80.7 ms[0m … [35m 82.7 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 14.3 ms[0m ± [32m  0.2 ms[0m    [User: [34m13.9 ms[0m, System: [34m2.4 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 14.0 ms[0m … [35m 14.5 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m886.2 ms[0m ± [32m 24.0 ms[0m    [User: [34m876.6 ms[0m, System: [34m6.8 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m849.2 ms[0m … [35m915.7 ms[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mGo[0m ran
[1;32m    1.42[0m ± [32m0.34[0m times faster than [35mChuks AOT[0m
[1;32m    2.54[0m ± [32m0.24[0m times faster than [35mBun[0m
[1;32m    4.58[0m ± [32m0.43[0m times faster than [35mJava[0m
[1;32m   14.50[0m ± [32m1.36[0m times faster than [35mNode.js[0m
[1;32m  157.73[0m ± [32m15.36[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 8.0 ± 1.8 | 6.3 | 10.9 | 1.42 ± 0.34 |
| `Go` | 5.6 ± 0.5 | 4.9 | 6.3 | 1.00 |
| `Java` | 25.7 ± 0.2 | 25.4 | 26.0 | 4.58 ± 0.43 |
| `Node.js` | 81.5 ± 0.8 | 80.7 | 82.7 | 14.50 ± 1.36 |
| `Bun` | 14.3 ± 0.2 | 14.0 | 14.5 | 2.54 ± 0.24 |
| `Python` | 886.2 ± 24.0 | 849.2 | 915.7 | 157.73 ± 15.36 |

### Prime Sieve (1M)

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m  5.7 ms[0m ± [32m  1.5 ms[0m    [User: [34m3.5 ms[0m, System: [34m1.8 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  4.3 ms[0m … [35m  8.2 ms[0m    [2m5 runs[0m
 
  [33mWarning[0m: Command took less than 5 ms to complete. Note that the results might be inaccurate because hyperfine can not calibrate the shell startup time much more precise than this limit. You can try to use the `-N`/`--shell=none` option to disable the shell completely.
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m  3.9 ms[0m ± [32m  0.3 ms[0m    [User: [34m2.5 ms[0m, System: [34m1.1 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  3.6 ms[0m … [35m  4.4 ms[0m    [2m5 runs[0m
 
  [33mWarning[0m: Command took less than 5 ms to complete. Note that the results might be inaccurate because hyperfine can not calibrate the shell startup time much more precise than this limit. You can try to use the `-N`/`--shell=none` option to disable the shell completely.
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 25.4 ms[0m ± [32m  0.3 ms[0m    [User: [34m25.4 ms[0m, System: [34m10.0 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 25.0 ms[0m … [35m 25.8 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 75.1 ms[0m ± [32m  0.5 ms[0m    [User: [34m65.7 ms[0m, System: [34m11.0 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 74.6 ms[0m … [35m 75.9 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 10.7 ms[0m ± [32m  0.3 ms[0m    [User: [34m11.5 ms[0m, System: [34m3.0 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 10.4 ms[0m … [35m 11.1 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m156.3 ms[0m ± [32m  5.0 ms[0m    [User: [34m148.6 ms[0m, System: [34m5.2 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m152.3 ms[0m … [35m163.5 ms[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mGo[0m ran
[1;32m    1.45[0m ± [32m0.40[0m times faster than [35mChuks AOT[0m
[1;32m    2.72[0m ± [32m0.21[0m times faster than [35mBun[0m
[1;32m    6.45[0m ± [32m0.48[0m times faster than [35mJava[0m
[1;32m   19.11[0m ± [32m1.42[0m times faster than [35mNode.js[0m
[1;32m   39.75[0m ± [32m3.20[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 5.7 ± 1.5 | 4.3 | 8.2 | 1.45 ± 0.40 |
| `Go` | 3.9 ± 0.3 | 3.6 | 4.4 | 1.00 |
| `Java` | 25.4 ± 0.3 | 25.0 | 25.8 | 6.45 ± 0.48 |
| `Node.js` | 75.1 ± 0.5 | 74.6 | 75.9 | 19.11 ± 1.42 |
| `Bun` | 10.7 ± 0.3 | 10.4 | 11.1 | 2.72 ± 0.21 |
| `Python` | 156.3 ± 5.0 | 152.3 | 163.5 | 39.75 ± 3.20 |

### N-Body Simulation (500K steps)

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 17.8 ms[0m ± [32m  1.5 ms[0m    [User: [34m16.5 ms[0m, System: [34m1.2 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 16.8 ms[0m … [35m 20.2 ms[0m    [2m5 runs[0m
 
  [33mWarning[0m: The first benchmarking run for this command was significantly slower than the rest (20.2 ms). This could be caused by (filesystem) caches that were not filled until after the first run. You are already using the '--warmup' option which helps to fill these caches before the actual benchmark. You can either try to increase the warmup count further or re-run this benchmark on a quiet system in case it was a random outlier. Alternatively, consider using the '--prepare' option to clear the caches before each timing run.
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 17.1 ms[0m ± [32m  0.1 ms[0m    [User: [34m16.0 ms[0m, System: [34m0.9 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 17.0 ms[0m … [35m 17.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 48.8 ms[0m ± [32m  3.6 ms[0m    [User: [34m62.0 ms[0m, System: [34m9.9 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 47.0 ms[0m … [35m 55.3 ms[0m    [2m5 runs[0m
 
  [33mWarning[0m: Statistical outliers were detected. Consider re-running this benchmark on a quiet system without any interferences from other programs. It might help to use the '--warmup' or '--prepare' options.
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 89.8 ms[0m ± [32m  1.0 ms[0m    [User: [34m80.5 ms[0m, System: [34m10.8 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 88.8 ms[0m … [35m 91.5 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 26.7 ms[0m ± [32m  0.1 ms[0m    [User: [34m28.1 ms[0m, System: [34m2.3 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 26.6 ms[0m … [35m 26.8 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 3.869 s[0m ± [32m 0.077 s[0m    [User: [34m3.851 s[0m, System: [34m0.013 s[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 3.777 s[0m … [35m 3.980 s[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mGo[0m ran
[1;32m    1.04[0m ± [32m0.09[0m times faster than [35mChuks AOT[0m
[1;32m    1.56[0m ± [32m0.01[0m times faster than [35mBun[0m
[1;32m    2.86[0m ± [32m0.21[0m times faster than [35mJava[0m
[1;32m    5.26[0m ± [32m0.07[0m times faster than [35mNode.js[0m
[1;32m  226.57[0m ± [32m4.68[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 17.8 ± 1.5 | 16.8 | 20.2 | 1.04 ± 0.09 |
| `Go` | 17.1 ± 0.1 | 17.0 | 17.2 | 1.00 |
| `Java` | 48.8 ± 3.6 | 47.0 | 55.3 | 2.86 ± 0.21 |
| `Node.js` | 89.8 ± 1.0 | 88.8 | 91.5 | 5.26 ± 0.07 |
| `Bun` | 26.7 ± 0.1 | 26.6 | 26.8 | 1.56 ± 0.01 |
| `Python` | 3869.3 ± 77.5 | 3777.1 | 3980.2 | 226.57 ± 4.68 |

### Binary Trees (depth 16)

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 21.1 ms[0m ± [32m  2.1 ms[0m    [User: [34m22.3 ms[0m, System: [34m4.3 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 19.7 ms[0m … [35m 24.6 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 26.7 ms[0m ± [32m  0.3 ms[0m    [User: [34m26.3 ms[0m, System: [34m2.8 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 26.4 ms[0m … [35m 27.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 34.0 ms[0m ± [32m  0.6 ms[0m    [User: [34m30.2 ms[0m, System: [34m12.1 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 33.2 ms[0m … [35m 34.9 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 86.2 ms[0m ± [32m  0.5 ms[0m    [User: [34m78.6 ms[0m, System: [34m13.9 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 85.6 ms[0m … [35m 86.7 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 21.2 ms[0m ± [32m  0.4 ms[0m    [User: [34m24.5 ms[0m, System: [34m9.8 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 20.8 ms[0m … [35m 21.8 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m548.1 ms[0m ± [32m  9.1 ms[0m    [User: [34m535.6 ms[0m, System: [34m9.2 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m536.8 ms[0m … [35m559.4 ms[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mChuks AOT[0m ran
[1;32m    1.01[0m ± [32m0.10[0m times faster than [35mBun[0m
[1;32m    1.27[0m ± [32m0.12[0m times faster than [35mGo[0m
[1;32m    1.61[0m ± [32m0.16[0m times faster than [35mJava[0m
[1;32m    4.08[0m ± [32m0.40[0m times faster than [35mNode.js[0m
[1;32m   25.96[0m ± [32m2.58[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 21.1 ± 2.1 | 19.7 | 24.6 | 1.00 |
| `Go` | 26.7 ± 0.3 | 26.4 | 27.2 | 1.27 ± 0.12 |
| `Java` | 34.0 ± 0.6 | 33.2 | 34.9 | 1.61 ± 0.16 |
| `Node.js` | 86.2 ± 0.5 | 85.6 | 86.7 | 4.08 ± 0.40 |
| `Bun` | 21.2 ± 0.4 | 20.8 | 21.8 | 1.01 ± 0.10 |
| `Python` | 548.1 ± 9.1 | 536.8 | 559.4 | 25.96 ± 2.58 |

### Quicksort (100K elements)

```
[1mBenchmark [0m[1m1[0m: Chuks AOT
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 10.0 ms[0m ± [32m  1.2 ms[0m    [User: [34m7.9 ms[0m, System: [34m2.1 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  8.7 ms[0m … [35m 11.8 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m2[0m: Go
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m  6.8 ms[0m ± [32m  0.6 ms[0m    [User: [34m5.7 ms[0m, System: [34m1.0 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m  6.3 ms[0m … [35m  7.6 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m3[0m: Java
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 27.8 ms[0m ± [32m  0.3 ms[0m    [User: [34m28.5 ms[0m, System: [34m9.1 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 27.4 ms[0m … [35m 28.0 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m4[0m: Node.js
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 84.4 ms[0m ± [32m  0.7 ms[0m    [User: [34m77.1 ms[0m, System: [34m11.3 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 83.6 ms[0m … [35m 85.2 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m5[0m: Bun
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m 25.5 ms[0m ± [32m  0.4 ms[0m    [User: [34m26.2 ms[0m, System: [34m6.3 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m 24.9 ms[0m … [35m 26.0 ms[0m    [2m5 runs[0m
 
[1mBenchmark [0m[1m6[0m: Python
  Time ([1;32mmean[0m ± [32mσ[0m):     [1;32m135.6 ms[0m ± [32m  2.0 ms[0m    [User: [34m128.8 ms[0m, System: [34m4.7 ms[0m]
  Range ([36mmin[0m … [35mmax[0m):   [36m133.7 ms[0m … [35m137.8 ms[0m    [2m5 runs[0m
 
[1mSummary[0m
  [36mGo[0m ran
[1;32m    1.45[0m ± [32m0.21[0m times faster than [35mChuks AOT[0m
[1;32m    3.72[0m ± [32m0.31[0m times faster than [35mBun[0m
[1;32m    4.07[0m ± [32m0.34[0m times faster than [35mJava[0m
[1;32m   12.33[0m ± [32m1.02[0m times faster than [35mNode.js[0m
[1;32m   19.82[0m ± [32m1.66[0m times faster than [35mPython[0m
```

| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `Chuks AOT` | 10.0 ± 1.2 | 8.7 | 11.8 | 1.45 ± 0.21 |
| `Go` | 6.8 ± 0.6 | 6.3 | 7.6 | 1.00 |
| `Java` | 27.8 ± 0.3 | 27.4 | 28.0 | 4.07 ± 0.34 |
| `Node.js` | 84.4 ± 0.7 | 83.6 | 85.2 | 12.33 ± 1.02 |
| `Bun` | 25.5 ± 0.4 | 24.9 | 26.0 | 3.72 ± 0.31 |
| `Python` | 135.6 ± 2.0 | 133.7 | 137.8 | 19.82 ± 1.66 |


---

## HTTP Server Benchmarks

**Config:** wrk -t4 -c100 -d10s — GET / → "Hello, World!"


| Runtime | Req/sec | Avg Latency | Transfer/s |
|---------|---------|-------------|------------|
| Chuks AOT **★** | 282718.28 | 348.10us | 20.49MB |
| Go (net/http) | 98534.35 | 0.99ms | 12.22MB |
| Java | 101014.46 | 0.97ms | 11.08MB |
| Bun | 165439.83 | 603.99us | 20.35MB |
| Node.js | 146122.57 | 699.73us | 25.08MB |
| Python | 22373.80 | 4.71ms | 2.77MB |

★ = fastest (highest requests/sec)
