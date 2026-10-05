#!/bin/bash
cd "$(dirname "$0")/.."

echo "=== WARM CACHE BENCHMARK ==="
echo ""

benchmarks=(
  "Fibonacci:build/fib.chuks.bin:benchmark/fib_benchmark/bench_go"
  "Matrix:build/matrix.chuks.bin:benchmark/matrix_multiply/bench_go"
  "PrimeSieve:build/sieve.chuks.bin:benchmark/prime_sieve/bench_go"
  "Quicksort:build/sort.chuks.bin:benchmark/quicksort/bench_go"
  "StringConcat:build/strings.chuks.bin:benchmark/string_concat/bench_go"
  "BinaryTrees:build/trees.chuks.bin:benchmark/binary_trees/bench_go"
  "NBody:build/nbody.chuks.bin:benchmark/nbody/bench_go"
  "OOP:build/oop.chuks.bin:benchmark/oop_benchmark/bench_go"
  "MapOps:build/maps.chuks.bin:benchmark/map_operations/bench_go"
)

run_median() {
  local bin=$1
  # warmup
  $bin > /dev/null 2>&1
  # 3 runs, collect real times
  local times=()
  for i in 1 2 3; do
    local t
    t=$( { time $bin > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' | sed 's/0m//;s/s//')
    times+=("$t")
  done
  # sort and take median
  echo "${times[@]}" | tr ' ' '\n' | sort -n | sed -n '2p'
}

printf "%-14s %10s %10s %8s\n" "Benchmark" "Chuks AOT" "Go" "Ratio"
printf "%-14s %10s %10s %8s\n" "---------" "---------" "---" "-----"

for entry in "${benchmarks[@]}"; do
  IFS=: read -r name cbin gbin <<< "$entry"
  ct=$(run_median "./$cbin")
  gt=$(run_median "./$gbin")
  if [ -n "$ct" ] && [ -n "$gt" ]; then
    ratio=$(echo "scale=2; $ct / $gt" | bc 2>/dev/null || echo "N/A")
    printf "%-14s %9ss %9ss %7sx\n" "$name" "$ct" "$gt" "$ratio"
  else
    printf "%-14s %10s %10s %8s\n" "$name" "$ct" "$gt" "ERR"
  fi
done
