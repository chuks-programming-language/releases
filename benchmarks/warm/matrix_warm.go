package main

import (
	"fmt"
	"time"
)

func runOnce(N int) int {
	A := make([]int, N*N)
	B := make([]int, N*N)
	C := make([]int, N*N)
	for i := 0; i < N*N; i++ {
		A[i] = i % 100
		B[i] = (i*3 + 7) % 100
	}
	for i := 0; i < N; i++ {
		for j := 0; j < N; j++ {
			sum := 0
			for k := 0; k < N; k++ {
				sum += A[i*N+k] * B[k*N+j]
			}
			C[i*N+j] = sum
		}
	}
	checksum := 0
	for i := 0; i < N; i++ {
		checksum += C[i*N+i]
	}
	return checksum
}

func main() {
	const iters = 12
	times := make([]int64, iters)
	sink := 0
	for i := 0; i < iters; i++ {
		t0 := time.Now()
		sink += runOnce(200)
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
