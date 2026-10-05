import time, sys
sys.setrecursionlimit(200000)
def quicksort(arr, lo, hi):
    if lo >= hi: return
    pivot = arr[hi]
    i = lo
    for j in range(lo, hi):
        if arr[j] <= pivot:
            arr[i], arr[j] = arr[j], arr[i]
            i += 1
    arr[i], arr[hi] = arr[hi], arr[i]
    quicksort(arr, lo, i-1)
    quicksort(arr, i+1, hi)
def runOnce(N):
    arr = [0] * N
    seed = 42
    for i in range(N):
        seed = (seed * 1103515245 + 12345) % 2147483648
        arr[i] = seed % 1000000
    quicksort(arr, 0, N-1)
    return arr[0] + arr[N-1]
ITERS = 12
times = []
sink = 0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += runOnce(100000)
    times.append((time.perf_counter() - t0) * 1000.0)
print(f"min={min(times[3:])} mean={sum(times[3:]) / (ITERS - 3)} sink={sink}")
