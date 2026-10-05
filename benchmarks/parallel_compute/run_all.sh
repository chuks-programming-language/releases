#!/bin/bash
# Parallel Computing Benchmark Runner
# Compares: Chuks (AOT), Chuks (VM), Go, Java, Node.js, Bun, Python
# Task: Count primes up to 5,000,000 using 4 parallel workers

set -e
cd "$(dirname "$0")"

RESULTS="results.txt"
echo "╔══════════════════════════════════════════════════════════════╗" | tee "$RESULTS"
echo "║     Parallel Computing Benchmark — Prime Count to 5M       ║" | tee -a "$RESULTS"
echo "║     4 parallel workers • $(date '+%Y-%m-%d %H:%M')                       ║" | tee -a "$RESULTS"
echo "║     Machine: $(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo 'unknown')  ║" | tee -a "$RESULTS"
echo "║     Cores: $(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo '?')                                                     ║" | tee -a "$RESULTS"
echo "╚══════════════════════════════════════════════════════════════╝" | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Chuks (AOT — compiled to native binary) ────────────────────────────────

echo "━━━ Chuks (AOT) ━━━" | tee -a "$RESULTS"
CHUKS_BIN="../../chuks"
$CHUKS_BIN build parallel_primes.chuks 2>/dev/null
../../build/parallel_primes.chuks.bin 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Chuks (VM — bytecode interpreter) ──────────────────────────────────────

echo "━━━ Chuks (VM) ━━━" | tee -a "$RESULTS"
$CHUKS_BIN run parallel_primes.chuks 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Go ─────────────────────────────────────────────────────────────────────

echo "━━━ Go ━━━" | tee -a "$RESULTS"
go build -o parallel_primes_go parallel_primes.go
./parallel_primes_go 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Java ───────────────────────────────────────────────────────────────────

echo "━━━ Java ━━━" | tee -a "$RESULTS"
javac ParallelPrimes.java
java ParallelPrimes 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Node.js ────────────────────────────────────────────────────────────────

echo "━━━ Node.js ━━━" | tee -a "$RESULTS"
node parallel_primes_node.js 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Bun ────────────────────────────────────────────────────────────────────

echo "━━━ Bun ━━━" | tee -a "$RESULTS"
bun parallel_primes_bun.js 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Python ─────────────────────────────────────────────────────────────────

echo "━━━ Python ━━━" | tee -a "$RESULTS"
python3 parallel_primes.py 2>&1 | tee -a "$RESULTS"
echo "" | tee -a "$RESULTS"

# ── Summary ────────────────────────────────────────────────────────────────

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$RESULTS"
echo "Done — results saved to $RESULTS" | tee -a "$RESULTS"
