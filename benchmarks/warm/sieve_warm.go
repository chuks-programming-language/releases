package main

import (
	"fmt"
	"time"
)

func runOnce(N int) int {
	sieve := make([]bool, N)
	for i := range sieve {
		sieve[i] = true
	}
	sieve[0] = false
	sieve[1] = false
	for i := 2; i*i < N; i++ {
		if sieve[i] {
			for j := i * i; j < N; j += i {
				sieve[j] = false
			}
		}
	}
	count := 0
	for _, v := range sieve {
		if v {
			count++
		}
	}
	return count
}

func main() {
	const iters = 12
	times := make([]int64, iters)
	sink := 0
	for i := 0; i < iters; i++ {
		t0 := time.Now()
		sink += runOnce(1000000)
		times[i] = time.Since(t0).Milliseconds()
	}
	var minV int64 = 1 << 60
	var sum int64 = 0
	for i := 3; i < iters; i++ {
		if times[i] < minV {
			minV = times[i]
		}
		sum += times[i]
	}
	mean := float64(sum) / float64(iters-3)
	fmt.Printf("min=%d mean=%g sink=%d\n", minV, mean, sink)
}
