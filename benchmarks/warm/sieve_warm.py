import time
def runOnce(N):
    sieve = [False] * N
    for k in range(N):
        sieve[k] = True
    sieve[0] = False; sieve[1] = False
    i = 2
    while i*i < N:
        if sieve[i]:
            for j in range(i*i, N, i):
                sieve[j] = False
        i += 1
    return sum(1 for v in sieve if v)
ITERS = 12
times = []
sink = 0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += runOnce(1000000)
    times.append((time.perf_counter() - t0) * 1000.0)
print(f"min={min(times[3:])} mean={sum(times[3:]) / (ITERS - 3)} sink={sink}")
