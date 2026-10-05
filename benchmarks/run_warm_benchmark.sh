#!/bin/bash
# In-process warm benchmark runner (no associative arrays — bash 3 compatible).

set -uo pipefail
cd "$(dirname "$0")/warm"

OUT_FILE="../warm_benchmark_results.md"
CHUKS_BIN="${CHUKS_BIN:-$HOME/chuks/bin/chuks}"
export DOTNET_ROOT="${DOTNET_ROOT:-/opt/homebrew/opt/dotnet/libexec}"

BENCHES="fib matrix sieve nbody trees sort"

workload_for() {
  case "$1" in
    fib)    echo "fib(36)" ;;
    matrix) echo "200x200 matmul" ;;
    sieve)  echo "primes < 1M" ;;
    nbody)  echo "5 bodies, 500k steps" ;;
    trees)  echo "depth 16 + 1000x depth 10" ;;
    sort)   echo "qsort N=100000 LCG" ;;
  esac
}

java_class_for() {
  case "$1" in
    fib)    echo "FibWarm" ;;
    matrix) echo "MatrixWarm" ;;
    sieve)  echo "SieveWarm" ;;
    nbody)  echo "NbodyWarm" ;;
    trees)  echo "TreesWarm" ;;
    sort)   echo "SortWarm" ;;
  esac
}

echo "==> Building Chuks AOT binaries..."
for b in $BENCHES; do
  echo "  - ${b}_warm"
  "$CHUKS_BIN" build "${b}_warm.chuks" >/dev/null 2>&1 || echo "    BUILD FAILED ${b}_warm.chuks"
done

echo "==> Building Go binaries..."
for b in $BENCHES; do
  echo "  - ${b}_warm.go"
  go build -o "${b}_warm.gobin" "${b}_warm.go" 2>&1 | tail -3 || true
done

echo "==> Compiling Java..."
javac *Warm.java 2>&1 | tail -5 || true

if command -v rustc >/dev/null 2>&1; then
  echo "==> Building Rust binaries..."
  for b in $BENCHES; do
    echo "  - ${b}_warm.rs"
    rustc -O "${b}_warm.rs" -o "${b}_warm.rsbin" 2>&1 | tail -3 || true
  done
fi

if command -v zig >/dev/null 2>&1; then
  echo "==> Building Zig binaries..."
  for b in $BENCHES; do
    echo "  - ${b}_warm.zig"
    zig build-exe -OReleaseFast -lc "${b}_warm.zig" -femit-bin="${b}_warm.zigbin" 2>&1 | tail -3 || true
  done
fi

if command -v kotlinc >/dev/null 2>&1; then
  echo "==> Building Kotlin jars..."
  for b in $BENCHES; do
    cls=$(java_class_for "$b")
    echo "  - ${cls}.kt"
    kotlinc "${cls}.kt" -include-runtime -d "${cls}.jar" 2>&1 | tail -3 || true
  done
fi

run_and_parse() {
  local out
  out=$(eval "$1" 2>&1) || { echo "FAIL"; return; }
  echo "$out" | grep -E '^min=' | tail -1
}
extract() { echo "$1" | grep -oE "$2=[0-9.eE+-]+" | head -1 | cut -d= -f2; }
fmt() { local minx="$1" meanx="$2"; if [[ -z "$minx" ]]; then echo "—"; else printf "%s / %s" "$minx" "$meanx"; fi; }

{
  echo "# Warm In-Process Benchmark Results"
  echo ""
  echo "Each benchmark runs the workload 12 times in a single process."
  echo "First 3 iterations are warmup (discarded). \`min / mean\` are over the remaining 9 iterations, in milliseconds."
  echo ""
  echo "Hardware: $(uname -m), $(sw_vers -productVersion 2>/dev/null || uname -sr)"
  echo "Generated: $(date)"
  echo ""
  printf "| Benchmark | Workload | Chuks VM | Chuks AOT | Go | Rust | Zig | C# | Java | Kotlin | Node.js | Bun | Python |\n"
  printf "|-----------|----------|---------:|----------:|---:|-----:|----:|---:|-----:|-------:|--------:|----:|-------:|\n"
} > "$OUT_FILE"

echo ""
echo "==> Running warm benchmarks..."
for b in $BENCHES; do
  echo "  -- $b --"
  jc=$(java_class_for "$b")
  wk=$(workload_for "$b")

  echo "     chuks VM..."
  r=$(run_and_parse "$CHUKS_BIN run ${b}_warm.chuks")
  cvm_min=$(extract "$r" min); cvm_mean=$(extract "$r" mean)

  echo "     chuks AOT..."
  if [[ -x "./build/${b}_warm" ]]; then r=$(run_and_parse "./build/${b}_warm"); else r="FAIL"; fi
  cao_min=$(extract "$r" min); cao_mean=$(extract "$r" mean)

  echo "     go..."
  r=$(run_and_parse "./${b}_warm.gobin")
  go_min=$(extract "$r" min); go_mean=$(extract "$r" mean)

  echo "     rust..."
  if [[ -x "./${b}_warm.rsbin" ]]; then r=$(run_and_parse "./${b}_warm.rsbin"); else r="FAIL"; fi
  rs_min=$(extract "$r" min); rs_mean=$(extract "$r" mean)

  echo "     zig..."
  if [[ -x "./${b}_warm.zigbin" ]]; then r=$(run_and_parse "./${b}_warm.zigbin"); else r="FAIL"; fi
  zg_min=$(extract "$r" min); zg_mean=$(extract "$r" mean)

  echo "     csharp..."
  if [[ -f "${b}_warm.cs" ]] && command -v dotnet >/dev/null 2>&1; then r=$(run_and_parse "dotnet run ${b}_warm.cs"); else r="FAIL"; fi
  cs_min=$(extract "$r" min); cs_mean=$(extract "$r" mean)

  echo "     java..."
  r=$(run_and_parse "java $jc")
  jv_min=$(extract "$r" min); jv_mean=$(extract "$r" mean)

  echo "     kotlin..."
  if [[ -f "${jc}.jar" ]]; then r=$(run_and_parse "java -jar ${jc}.jar"); else r="FAIL"; fi
  kt_min=$(extract "$r" min); kt_mean=$(extract "$r" mean)

  echo "     node..."
  r=$(run_and_parse "node ${b}_warm.js")
  nd_min=$(extract "$r" min); nd_mean=$(extract "$r" mean)

  echo "     bun..."
  r=$(run_and_parse "bun ${b}_warm.js")
  bn_min=$(extract "$r" min); bn_mean=$(extract "$r" mean)

  echo "     python..."
  r=$(run_and_parse "python3 ${b}_warm.py")
  py_min=$(extract "$r" min); py_mean=$(extract "$r" mean)

  printf "| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n" \
    "$b" "$wk" \
    "$(fmt "$cvm_min" "$cvm_mean")" \
    "$(fmt "$cao_min" "$cao_mean")" \
    "$(fmt "$go_min"  "$go_mean")" \
    "$(fmt "$rs_min"  "$rs_mean")" \
    "$(fmt "$zg_min"  "$zg_mean")" \
    "$(fmt "$cs_min"  "$cs_mean")" \
    "$(fmt "$jv_min"  "$jv_mean")" \
    "$(fmt "$kt_min"  "$kt_mean")" \
    "$(fmt "$nd_min"  "$nd_mean")" \
    "$(fmt "$bn_min"  "$bn_mean")" \
    "$(fmt "$py_min"  "$py_mean")" \
    >> "$OUT_FILE"
done

echo ""
echo "==> Results written to $OUT_FILE"
cat "$OUT_FILE"
