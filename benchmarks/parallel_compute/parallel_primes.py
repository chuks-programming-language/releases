# Parallel Prime Counting Benchmark — Python (multiprocessing)
import time
import multiprocessing

def is_prime(n):
    if n < 2: return False
    if n < 4: return True
    if n % 2 == 0 or n % 3 == 0: return False
    i = 5
    while i * i <= n:
        if n % i == 0 or n % (i + 2) == 0: return False
        i += 6
    return True

def count_primes_range(args):
    start, end = args
    count = 0
    i = start
    if i % 2 == 0: i += 1
    while i < end:
        if is_prime(i): count += 1
        i += 2
    if start <= 2 and end > 2: count += 1
    return count

if __name__ == '__main__':
    N = 5_000_000
    WORKERS = 4
    chunk_size = N // WORKERS

    # Sequential
    seq_start = time.time()
    seq_count = count_primes_range((0, N))
    seq_ms = int((time.time() - seq_start) * 1000)

    # Parallel (4 processes)
    par_start = time.time()
    chunks = []
    for w in range(WORKERS):
        s = w * chunk_size
        e = N if w == WORKERS - 1 else s + chunk_size
        chunks.append((s, e))

    with multiprocessing.Pool(WORKERS) as pool:
        results = pool.map(count_primes_range, chunks)

    par_count = sum(results)
    par_ms = int((time.time() - par_start) * 1000)

    print(f"Python Parallel Prime Count (N={N})")
    print(f"Sequential: {seq_count} primes in {seq_ms}ms")
    print(f"Parallel:   {par_count} primes in {par_ms}ms")
    if par_ms > 0:
        print(f"Speedup:    {seq_ms // par_ms}x")
