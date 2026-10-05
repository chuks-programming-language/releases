#!/bin/bash
# Chuks compute benchmark — VM + AOT vs Go, Java, Node, Bun, Python
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHUKS="$HOME/chuks/bin/chuks"
WARMUP=1
RUNS=5
REPORT="$SCRIPT_DIR/compute_benchmark_results.md"

: > "$REPORT"
{
    echo "# Chuks Compute Benchmark (VM + AOT vs others)"
    echo ""
    echo "**Date:** $(date)"
    echo "**Platform:** $(uname -s) $(uname -m) — $(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo unknown)"
    echo "**Config:** hyperfine ${WARMUP} warmup, ${RUNS} runs"
    echo ""
} >> "$REPORT"

build_one() {
    local dir="$1" chuks_src="$2" go_src="$3" java_src="$4"
    cd "$dir"
    rm -rf build
    "$CHUKS" build "$chuks_src" > /dev/null
    go build -o "${go_src%.go}_go" "$go_src"
    javac "$java_src"
}

echo "── Building all benchmarks ──"
build_one "$SCRIPT_DIR/fib_benchmark"     fib.chuks    fib.go    Fib.java
build_one "$SCRIPT_DIR/matrix_multiply"   matrix.chuks matrix.go Matrix.java
build_one "$SCRIPT_DIR/prime_sieve"       sieve.chuks  sieve.go  Sieve.java
build_one "$SCRIPT_DIR/nbody"             nbody.chuks  nbody.go  Nbody.java
build_one "$SCRIPT_DIR/binary_trees"      trees.chuks  trees.go  Trees.java
build_one "$SCRIPT_DIR/quicksort"         sort.chuks   sort.go   Sort.java
echo "── Build complete ──"

run_bench() {
    local name="$1" dir="$2" chuks_src="$3" aot_bin="$4" go_bin="$5" java_cls="$6" js_file="$7" py_file="$8"
    cd "$dir"
    echo ""
    echo "══════════════ $name ══════════════"

    hyperfine \
        --warmup "$WARMUP" \
        --runs "$RUNS" \
        --export-markdown /tmp/hf.md \
        -n "Chuks VM"  "$CHUKS run $chuks_src" \
        -n "Chuks AOT" "$aot_bin" \
        -n "Go"        "$go_bin" \
        -n "Java"      "java -cp . $java_cls" \
        -n "Node.js"   "node $js_file" \
        -n "Bun"       "bun $js_file" \
        -n "Python"    "python3 $py_file"

    {
        echo "## $name"
        echo ""
        cat /tmp/hf.md
        echo ""
    } >> "$REPORT"
}

run_bench "Fibonacci (fib 38)"           "$SCRIPT_DIR/fib_benchmark"   fib.chuks    ./build/fib    ./fib_go    Fib    fib.js    fib.py
run_bench "Matrix Multiply (200x200)"    "$SCRIPT_DIR/matrix_multiply" matrix.chuks ./build/matrix ./matrix_go Matrix matrix.js matrix.py
run_bench "Prime Sieve (1M)"             "$SCRIPT_DIR/prime_sieve"     sieve.chuks  ./build/sieve  ./sieve_go  Sieve  sieve.js  sieve.py
run_bench "N-Body (500K steps)"          "$SCRIPT_DIR/nbody"           nbody.chuks  ./build/nbody  ./nbody_go  Nbody  nbody.js  nbody.py
run_bench "Binary Trees (depth 16)"      "$SCRIPT_DIR/binary_trees"    trees.chuks  ./build/trees  ./trees_go  Trees  trees.js  trees.py
run_bench "Quicksort (100K)"             "$SCRIPT_DIR/quicksort"       sort.chuks   ./build/sort   ./sort_go   Sort   sort.js   sort.py

echo ""
echo "── Done. Report: $REPORT ──"
