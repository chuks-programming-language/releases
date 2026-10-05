import time, sys
sys.setrecursionlimit(10000)
def fib(n):
    if n <= 1: return n
    return fib(n-1) + fib(n-2)
ITERS = 12
times = []
sink = 0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += fib(36)
    times.append((time.perf_counter() - t0) * 1000.0)
minV = min(times[3:])
mean = sum(times[3:]) / (ITERS - 3)
print(f"min={minV} mean={mean} sink={sink}")
