package main

import (
	"fmt"
	"time"
)

func quicksort(arr []int, lo, hi int) {
	if lo >= hi {
		return
	}
	pivot := arr[hi]
	i := lo
	for j := lo; j < hi; j++ {
		if arr[j] <= pivot {
			arr[i], arr[j] = arr[j], arr[i]
			i++
		}
	}
	arr[i], arr[hi] = arr[hi], arr[i]
	quicksort(arr, lo, i-1)
	quicksort(arr, i+1, hi)
}

func runOnce(N int) int {
	arr := make([]int, N)
	seed := 42
	for i := 0; i < N; i++ {
		seed = (seed*1103515245 + 12345) % 2147483648
		arr[i] = seed % 1000000
	}
	quicksort(arr, 0, N-1)
	return arr[0] + arr[N-1]
}

func main() {
	const iters = 12
	times := make([]int64, iters)
	sink := 0
	for i := 0; i < iters; i++ {
		t0 := time.Now()
		sink += runOnce(100000)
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
