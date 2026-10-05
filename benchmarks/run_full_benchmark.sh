#!/bin/bash
# ═══════════════════════════════════════════════════════════════════
#  Chuks Language — Full Performance Benchmark Suite
#  Tests: CPU Compute + HTTP Server Throughput
#  Compares: Chuks AOT, Go, Java, Node.js, Bun, Python
#  Uses: hyperfine (CPU) + wrk (HTTP)
# ═══════════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHUKS_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CHUKS="$HOME/chuks/bin/chuks"
REPORT="$SCRIPT_DIR/full_benchmark_results.md"
WARMUP=1
RUNS=5

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# HTTP config
WRK_THREADS=4
WRK_CONNS=100
WRK_DURATION=10s
PORT=9090
HTTP_WARMUP=2
COOLDOWN=2

header() {
    echo ""
    echo -e "${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
    printf "${BOLD}║  %-60s║${NC}\n" "$1"
    echo -e "${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

section() {
    echo -e "${CYAN}━━━ $1 ━━━${NC}"
}

# ═══════════════════════════════════════════════════════════════
#  PART 1: BUILD ALL CPU BENCHMARKS
# ═══════════════════════════════════════════════════════════════
header "Building All Benchmark Programs"

BENCH_FIB="$SCRIPT_DIR/fib_benchmark"
section "Building Fibonacci"
cd "$BENCH_FIB"
"$CHUKS" build fib.chuks 2>/dev/null
go build -o fib_go fib.go
javac Fib.java
echo "  ✓ Fibonacci built"

BENCH_MAT="$SCRIPT_DIR/matrix_multiply"
section "Building Matrix Multiply"
cd "$BENCH_MAT"
"$CHUKS" build matrix.chuks 2>/dev/null
go build -o matrix_go matrix.go
javac Matrix.java
echo "  ✓ Matrix Multiply built"

BENCH_PRIME="$SCRIPT_DIR/prime_sieve"
section "Building Prime Sieve"
cd "$BENCH_PRIME"
"$CHUKS" build sieve.chuks 2>/dev/null
go build -o sieve_go sieve.go
javac Sieve.java
echo "  ✓ Prime Sieve built"

BENCH_NBODY="$SCRIPT_DIR/nbody"
section "Building N-Body"
cd "$BENCH_NBODY"
"$CHUKS" build nbody.chuks 2>/dev/null
go build -o nbody_go nbody.go
javac Nbody.java
echo "  ✓ N-Body built"

BENCH_BTREE="$SCRIPT_DIR/binary_trees"
section "Building Binary Trees"
cd "$BENCH_BTREE"
"$CHUKS" build trees.chuks 2>/dev/null
go build -o trees_go trees.go
javac Trees.java
echo "  ✓ Binary Trees built"

BENCH_QS="$SCRIPT_DIR/quicksort"
section "Building Quicksort"
cd "$BENCH_QS"
"$CHUKS" build sort.chuks 2>/dev/null
go build -o sort_go sort.go
javac Sort.java
echo "  ✓ Quicksort built"

section "Building HTTP Servers"
cd "$CHUKS_ROOT"
"$CHUKS" build tests/benchmark_suite/bench_http_server.chuks 2>/dev/null
cd "$SCRIPT_DIR"
go build -o go_stdlib_server go_server_stdlib.go 2>/dev/null
echo "  ✓ HTTP Servers built"

echo ""
echo -e "${GREEN}All benchmark programs built successfully.${NC}"

# ═══════════════════════════════════════════════════════════════
#  PART 2: CPU COMPUTE BENCHMARKS (hyperfine)
# ═══════════════════════════════════════════════════════════════
header "CPU Compute Benchmarks (hyperfine: ${WARMUP} warmup, ${RUNS} runs)"

cat > "$REPORT" << EOF
# Chuks Performance Benchmark Results

**Date:** $(date)
**Platform:** $(uname -s) $(uname -m) — $(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo "unknown")
**Tool:** hyperfine (${WARMUP} warmup, ${RUNS} runs) + wrk (${WRK_THREADS}t, ${WRK_CONNS}c, ${WRK_DURATION})

---

## CPU Compute Benchmarks

EOF

run_cpu_bench() {
    local name="$1"
    local dir="$2"
    local chuks_bin="$3"
    local go_bin="$4"
    local java_class="$5"
    local js_file="$6"
    local py_file="$7"

    header "Benchmark: $name"
    cd "$dir"

    echo "### $name" >> "$REPORT"
    echo "" >> "$REPORT"
    echo '```' >> "$REPORT"

    hyperfine \
        --warmup "$WARMUP" \
        --runs "$RUNS" \
        --export-markdown /tmp/hf_result.md \
        --style full \
        -n "Chuks AOT" "$chuks_bin" \
        -n "Go" "$go_bin" \
        -n "Java" "java -cp . $java_class" \
        -n "Node.js" "node $js_file" \
        -n "Bun" "bun $js_file" \
        -n "Python" "python3 $py_file" \
        2>&1 | tee -a "$REPORT"

    echo '```' >> "$REPORT"
    echo "" >> "$REPORT"

    if [ -f /tmp/hf_result.md ]; then
        cat /tmp/hf_result.md >> "$REPORT"
        echo "" >> "$REPORT"
    fi
}

run_cpu_bench "Fibonacci (recursive fib(38))" \
    "$BENCH_FIB" "./build/fib" "./fib_go" "Fib" "fib.js" "fib.py"

run_cpu_bench "Matrix Multiply (200×200)" \
    "$BENCH_MAT" "./build/matrix" "./matrix_go" "Matrix" "matrix.js" "matrix.py"

run_cpu_bench "Prime Sieve (1M)" \
    "$BENCH_PRIME" "./build/sieve" "./sieve_go" "Sieve" "sieve.js" "sieve.py"

run_cpu_bench "N-Body Simulation (500K steps)" \
    "$BENCH_NBODY" "./build/nbody" "./nbody_go" "Nbody" "nbody.js" "nbody.py"

run_cpu_bench "Binary Trees (depth 16)" \
    "$BENCH_BTREE" "./build/trees" "./trees_go" "Trees" "trees.js" "trees.py"

run_cpu_bench "Quicksort (100K elements)" \
    "$BENCH_QS" "./build/sort" "./sort_go" "Sort" "sort.js" "sort.py"


# ═══════════════════════════════════════════════════════════════
#  PART 3: HTTP SERVER BENCHMARKS (wrk)
# ═══════════════════════════════════════════════════════════════
header "HTTP Server Benchmarks (wrk -t${WRK_THREADS} -c${WRK_CONNS} -d${WRK_DURATION})"

cat >> "$REPORT" << EOF

---

## HTTP Server Benchmarks

**Config:** wrk -t${WRK_THREADS} -c${WRK_CONNS} -d${WRK_DURATION} — GET / → "Hello, World!"

EOF

kill_port() {
    lsof -ti:$PORT 2>/dev/null | xargs kill -9 2>/dev/null || true
    sleep "$COOLDOWN"
}

wait_server() {
    local max=50
    local n=0
    while ! curl -s "http://localhost:$PORT/" > /dev/null 2>&1; do
        sleep 0.2
        n=$((n + 1))
        if [ $n -ge $max ]; then
            echo -e "  ${RED}✗ Server failed to start on port $PORT${NC}"
            return 1
        fi
    done
    local curl_pids=()
    for i in $(seq 1 200); do
        curl -s "http://localhost:$PORT/" > /dev/null 2>&1 &
        curl_pids+=($!)
    done
    for pid in "${curl_pids[@]}"; do
        wait "$pid" 2>/dev/null || true
    done
    sleep "$HTTP_WARMUP"
    return 0
}

declare -a HTTP_NAMES
declare -a HTTP_RPS
declare -a HTTP_LAT
declare -a HTTP_XFER

run_http_bench() {
    local name="$1"
    local start_cmd="$2"

    section "HTTP: $name"
    kill_port

    eval "$start_cmd" &
    local pid=$!

    if wait_server; then
        echo -e "  ${CYAN}Running wrk for ${WRK_DURATION}...${NC}"
        local output
        output=$(wrk -t"$WRK_THREADS" -c"$WRK_CONNS" -d"$WRK_DURATION" "http://localhost:$PORT/" 2>&1)
        echo "$output"

        local rps=$(echo "$output" | grep "Requests/sec:" | awk '{print $2}')
        local lat=$(echo "$output" | grep "Latency" | awk '{print $2}')
        local xfer=$(echo "$output" | grep "Transfer/sec:" | awk '{print $2}')

        HTTP_NAMES+=("$name")
        HTTP_RPS+=("${rps:-0}")
        HTTP_LAT+=("${lat:-n/a}")
        HTTP_XFER+=("${xfer:-0}")
    fi

    kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true
    kill_port
}

# 1. Chuks AOT
run_http_bench "Chuks AOT" "$CHUKS_ROOT/build/bench_http_server"

# 2. Go (net/http)
run_http_bench "Go (net/http)" "$SCRIPT_DIR/go_stdlib_server"

# 3. Java
cat > /tmp/JavaBench.java << 'JEOF'
import com.sun.net.httpserver.HttpServer;
import java.io.OutputStream;
import java.net.InetSocketAddress;

public class JavaBench {
    public static void main(String[] args) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress(9090), 0);
        byte[] hello = "Hello, World!".getBytes();
        server.createContext("/", exchange -> {
            exchange.getResponseHeaders().set("Content-Type", "text/plain");
            exchange.sendResponseHeaders(200, hello.length);
            try (OutputStream os = exchange.getResponseBody()) { os.write(hello); }
        });
        server.setExecutor(java.util.concurrent.Executors.newFixedThreadPool(
            Runtime.getRuntime().availableProcessors()));
        server.start();
    }
}
JEOF
javac /tmp/JavaBench.java -d /tmp 2>/dev/null
run_http_bench "Java" "java -cp /tmp JavaBench"

# 4. Bun
cat > /tmp/bun_bench.js << 'BUNEOF'
const server = Bun.serve({
  port: 9090,
  fetch(req) {
    return new Response("Hello, World!");
  },
});
BUNEOF
run_http_bench "Bun" "bun /tmp/bun_bench.js"

# 5. Node.js
cat > /tmp/node_bench.js << 'NODEEOF'
const http = require("http");
http.createServer((req, res) => {
  res.writeHead(200, { "Content-Type": "text/plain" });
  res.end("Hello, World!");
}).listen(9090);
NODEEOF
run_http_bench "Node.js" "node /tmp/node_bench.js"

# 6. Python
cat > /tmp/py_bench.py << 'PYEOF'
import http.server, socketserver

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type","text/plain")
        self.end_headers()
        self.wfile.write(b"Hello, World!")
    def log_message(self, format, *args): pass

with socketserver.TCPServer(("", 9090), H) as s:
    s.serve_forever()
PYEOF
run_http_bench "Python" "python3 /tmp/py_bench.py"


# ═══════════════════════════════════════════════════════════════
#  PART 4: RESULTS SUMMARY
# ═══════════════════════════════════════════════════════════════
header "HTTP BENCHMARK RESULTS"

printf "${BOLD}%-20s  %12s  %12s  %12s${NC}\n" "Runtime" "Req/sec" "Avg Latency" "Transfer/s"
echo "──────────────────────────────────────────────────────────────"

best_rps=0
best_idx=0
for i in "${!HTTP_NAMES[@]}"; do
    rps_num=$(echo "${HTTP_RPS[$i]}" | tr -d ',' | awk '{printf "%.0f", $1}' 2>/dev/null)
    if [ "$rps_num" -gt "$best_rps" ] 2>/dev/null; then
        best_rps=$rps_num
        best_idx=$i
    fi
done

for i in "${!HTTP_NAMES[@]}"; do
    if [ "$i" -eq "$best_idx" ]; then
        printf "${GREEN}${BOLD}%-20s  %12s  %12s  %12s  ★${NC}\n" \
            "${HTTP_NAMES[$i]}" "${HTTP_RPS[$i]}" "${HTTP_LAT[$i]}" "${HTTP_XFER[$i]}"
    else
        printf "%-20s  %12s  %12s  %12s\n" \
            "${HTTP_NAMES[$i]}" "${HTTP_RPS[$i]}" "${HTTP_LAT[$i]}" "${HTTP_XFER[$i]}"
    fi
done

echo ""
echo -e "  ${YELLOW}★ = fastest (highest req/sec)${NC}"

cat >> "$REPORT" << EOF

| Runtime | Req/sec | Avg Latency | Transfer/s |
|---------|---------|-------------|------------|
EOF

for i in "${!HTTP_NAMES[@]}"; do
    star=""
    [ "$i" -eq "$best_idx" ] && star=" **★**"
    echo "| ${HTTP_NAMES[$i]}${star} | ${HTTP_RPS[$i]} | ${HTTP_LAT[$i]} | ${HTTP_XFER[$i]} |" >> "$REPORT"
done

cat >> "$REPORT" << EOF

★ = fastest (highest requests/sec)
EOF

echo ""
echo -e "${GREEN}Full report saved to: ${REPORT}${NC}"
echo ""
echo "Done."
