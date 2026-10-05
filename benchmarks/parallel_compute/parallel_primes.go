package main

import (
	"fmt"
	"sync"
	"time"
)

func isPrime(n int) bool {
	if n < 2 {
		return false
	}
	if n < 4 {
		return true
	}
	if n%2 == 0 || n%3 == 0 {
		return false
	}
	for i := 5; i*i <= n; i += 6 {
		if n%i == 0 || n%(i+2) == 0 {
			return false
		}
	}
	return true
}

func countPrimesRange(start, end int) int {
	count := 0
	i := start
	if i%2 == 0 {
		i++
	}
	for ; i < end; i += 2 {
		if isPrime(i) {
			count++
		}
	}
	if start <= 2 && end > 2 {
		count++
	}
	return count
}

func main() {
	N := 5_000_000
	WORKERS := 4
	chunkSize := N / WORKERS

	// Sequential
	seqStart := time.Now()
	seqCount := countPrimesRange(0, N)
	seqMs := time.Since(seqStart).Milliseconds()

	// Parallel (4 goroutines)
	parStart := time.Now()
	results := make([]int, WORKERS)
	var wg sync.WaitGroup
	for w := 0; w < WORKERS; w++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			s := id * chunkSize
			e := s + chunkSize
			if id == WORKERS-1 {
				e = N
			}
			results[id] = countPrimesRange(s, e)
		}(w)
	}
	wg.Wait()
	parCount := 0
	for _, r := range results {
		parCount += r
	}
	parMs := time.Since(parStart).Milliseconds()

	fmt.Printf("Go Parallel Prime Count (N=%d)\n", N)
	fmt.Printf("Sequential: %d primes in %dms\n", seqCount, seqMs)
	fmt.Printf("Parallel:   %d primes in %dms\n", parCount, parMs)
	if parMs > 0 {
		fmt.Printf("Speedup:    %dx\n", seqMs/parMs)
	}
}