package main

import (
	"fmt"
	"time"
)

type TreeNode struct {
	Left  *TreeNode
	Right *TreeNode
	Value int
}

func (t *TreeNode) Check() int {
	if t.Left == nil {
		return t.Value
	}
	return t.Value + t.Left.Check() - t.Right.Check()
}

func buildTree(depth int) *TreeNode {
	if depth == 0 {
		return &TreeNode{Value: 1}
	}
	return &TreeNode{Value: depth, Left: buildTree(depth - 1), Right: buildTree(depth - 1)}
}

func runOnce() int {
	c := buildTree(16).Check()
	sum := 0
	for i := 0; i < 1000; i++ {
		sum += buildTree(10).Check()
	}
	return c + sum
}

func main() {
	const iters = 12
	times := make([]int64, iters)
	sink := 0
	for i := 0; i < iters; i++ {
		t0 := time.Now()
		sink += runOnce()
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
