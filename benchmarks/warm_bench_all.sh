#!/bin/bash
cd "$(dirname "$0")/.."

echo "=== WARM CACHE FULL BENCHMARK ==="
echo ""

run_median() {
  local cmd=$1
  # warmup
  eval "$cmd" > /dev/null 2>&1
  # 3 runs
  local times=()
  for i in 1 2 3; do
    local t
    t=$( { time eval "$cmd" > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' | sed 's/0m//;s/s//')
    times+=("$t")
  done
  echo "${times[@]}" | tr ' ' '\n' | sort -n | sed -n '2p'
}

printf "%-14s %8s %8s %8s %8s %8s %8s %8s\n" "Benchmark" "ChuksAOT" "Go" "Java" "Node" "Bun" "Python" "ChuksVM"
printf "%-14s %8s %8s %8s %8s %8s %8s %8s\n" "---------" "--------" "----" "------" "------" "-----" "--------" "-------"

# Fibonacci
d=benchmark/fib_benchmark
javac $d/Fib.java -d $d 2>/dev/null
c=$(run_median "./build/fib.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Fib")
n=$(run_median "node $d/fib.js")
b=$(run_median "bun $d/fib.js")
p=$(run_median "python3 $d/fib.py")
v=$(run_median "~/chuks/bin/chuks run $d/fib.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "Fibonacci" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# Matrix
d=benchmark/matrix_multiply
javac $d/Matrix.java -d $d 2>/dev/null
c=$(run_median "./build/matrix.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Matrix")
n=$(run_median "node $d/matrix.js")
b=$(run_median "bun $d/matrix.js")
p=$(run_median "python3 $d/matrix.py")
v=$(run_median "~/chuks/bin/chuks run $d/matrix.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "Matrix" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# Prime Sieve
d=benchmark/prime_sieve
javac $d/Sieve.java -d $d 2>/dev/null
c=$(run_median "./build/sieve.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Sieve")
n=$(run_median "node $d/sieve.js")
b=$(run_median "bun $d/sieve.js")
p=$(run_median "python3 $d/sieve.py")
v=$(run_median "~/chuks/bin/chuks run $d/sieve.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "PrimeSieve" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# Quicksort
d=benchmark/quicksort
javac $d/Sort.java -d $d 2>/dev/null
c=$(run_median "./build/sort.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Sort")
n=$(run_median "node $d/sort.js")
b=$(run_median "bun $d/sort.js")
p=$(run_median "python3 $d/sort.py")
v=$(run_median "~/chuks/bin/chuks run $d/sort.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "Quicksort" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# String Concat
d=benchmark/string_concat
javac $d/Strings.java -d $d 2>/dev/null
c=$(run_median "./build/strings.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Strings")
n=$(run_median "node $d/strings.js")
b=$(run_median "bun $d/strings.js")
p=$(run_median "python3 $d/strings.py")
v=$(run_median "~/chuks/bin/chuks run $d/strings.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "StringConcat" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# Binary Trees
d=benchmark/binary_trees
javac $d/Trees.java -d $d 2>/dev/null
c=$(run_median "./build/trees.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Trees")
n=$(run_median "node $d/trees.js")
b=$(run_median "bun $d/trees.js")
p=$(run_median "python3 $d/trees.py")
v=$(run_median "~/chuks/bin/chuks run $d/trees.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "BinaryTrees" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# N-Body
d=benchmark/nbody
javac $d/NBody.java -d $d 2>/dev/null
c=$(run_median "./build/nbody.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d NBody")
n=$(run_median "node $d/nbody.js")
b=$(run_median "bun $d/nbody.js")
p=$(run_median "python3 $d/nbody.py")
v=$(run_median "~/chuks/bin/chuks run $d/nbody.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "NBody" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# OOP
d=benchmark/oop_benchmark
javac $d/OOP.java -d $d 2>/dev/null
c=$(run_median "./build/oop.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d OOP")
n=$(run_median "node $d/oop.js")
b=$(run_median "bun $d/oop.js")
p=$(run_median "python3 $d/oop.py")
v=$(run_median "~/chuks/bin/chuks run $d/oop.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "OOP" "$c" "$g" "$j" "$n" "$b" "$p" "$v"

# Map Operations
d=benchmark/map_operations
javac $d/Maps.java -d $d 2>/dev/null
c=$(run_median "./build/maps.chuks.bin")
g=$(run_median "./$d/bench_go")
j=$(run_median "java -cp $d Maps")
n=$(run_median "node $d/maps.js")
b=$(run_median "bun $d/maps.js")
p=$(run_median "python3 $d/maps.py")
v=$(run_median "~/chuks/bin/chuks run $d/maps.chuks")
printf "%-14s %7ss %7ss %7ss %7ss %7ss %7ss %7ss\n" "MapOps" "$c" "$g" "$j" "$n" "$b" "$p" "$v"
