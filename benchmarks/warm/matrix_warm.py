import time
def runOnce(N):
    A = [i % 100 for i in range(N*N)]
    B = [(i*3+7) % 100 for i in range(N*N)]
    C = [0] * (N*N)
    for i in range(N):
        for j in range(N):
            s = 0
            for k in range(N):
                s += A[i*N+k] * B[k*N+j]
            C[i*N+j] = s
    return sum(C[i*N+i] for i in range(N))
ITERS = 12
times = []
sink = 0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += runOnce(200)
    times.append((time.perf_counter() - t0) * 1000.0)
minV = min(times[3:])
mean = sum(times[3:]) / (ITERS - 3)
print(f"min={minV} mean={mean} sink={sink}")
