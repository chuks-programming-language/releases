#!/bin/bash
# ============================================================
#  Chuks HTTP Benchmark
#  Chuks vs Go vs Java vs Bun vs Node.js vs Python
#  Uses: hey (HTTP load generator)
# ============================================================

BENCH_DIR="$(cd "$(dirname "$0")" && pwd)"
CHUKS_ROOT="$(dirname "$BENCH_DIR")"
CHUKS_BIN="$CHUKS_ROOT/chuks"

REQUESTS=100000
CONCURRENCY=200
WARMUP_REQUESTS=5000
WARMUP_CONCURRENCY=50

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

RESULTS_FILE="$BENCH_DIR/results.txt"
> "$RESULTS_FILE"

PORT_CHUKS=9000
PORT_GO=9001
PORT_JAVA=9002
PORT_BUN=9003
PORT_NODE=9004
PORT_PYTHON=9005

kill_port() {
    lsof -ti :"$1" 2>/dev/null | xargs kill -9 2>/dev/null || true
}

wait_for_port() {
    local port=$1
    local name=$2
    local i=0
    while ! curl -sf "http://localhost:$port/" > /dev/null 2>&1; do
        sleep 0.3
        i=$((i + 1))
        if [ $i -ge 45 ]; then
            echo -e "${RED}  TIMEOUT: $name on port $port${NC}"
            return 1
        fi
    done
    echo -e "  ${GREEN}$name ready${NC}"
    return 0
}

run_bench() {
    local name=$1
    local port=$2
    local endpoint=$3
    local tmpfile="/tmp/hey_bench_$$.txt"

    echo -e "${CYAN}  Warming up...${NC}"
    hey -n $WARMUP_REQUESTS -c $WARMUP_CONCURRENCY "http://localhost:$port$endpoint" > /dev/null 2>&1
    sleep 1

    echo -e "${CYAN}  Running $REQUESTS reqs @ $CONCURRENCY concurrency on $endpoint ...${NC}"
    hey -n $REQUESTS -c $CONCURRENCY "http://localhost:$port$endpoint" > "$tmpfile" 2>&1

    local rps avg fastest slowest p50 p99
    rps=$(grep "Requests/sec:" "$tmpfile" | awk '{print $2}')
    avg=$(awk '/^  Average:/{print $2}' "$tmpfile")
    fastest=$(awk '/^  Fastest:/{print $2}' "$tmpfile")
    slowest=$(awk '/^  Slowest:/{print $2}' "$tmpfile")
    p50=$(awk '/^  50% in /{print $3}' "$tmpfile")
    p99=$(awk '/^  99% in /{print $3}' "$tmpfile")

    echo -e "${GREEN}  => ${BOLD}${rps} req/s${NC}${GREEN}  avg=${avg}s  p50=${p50}s  p99=${p99}s${NC}"

    printf "%-12s %-8s %14s req/s   avg=%-10s  p50=%-10s  p99=%-10s\n" \
        "$name" "$endpoint" "$rps" "${avg}s" "${p50}s" "${p99}s" >> "$RESULTS_FILE"
    rm -f "$tmpfile"
}

stop_server() {
    local pid=$1
    local port=$2
    kill "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
    kill_port "$port"
    sleep 1
}

echo ""
echo -e "${BOLD}========================================${NC}"
echo -e "${BOLD}   Chuks HTTP Benchmark Suite${NC}"
echo -e "${BOLD}   $REQUESTS requests, $CONCURRENCY concurrency${NC}"
echo -e "${BOLD}========================================${NC}"
echo ""

# Cleanup first
for port in $PORT_CHUKS $PORT_GO $PORT_JAVA $PORT_BUN $PORT_NODE $PORT_PYTHON; do
    kill_port $port
done
sleep 1

# ------ 1. CHUKS ------
echo -e "${BOLD}[1/6] Chuks (fasthttp)${NC}"
cd "$CHUKS_ROOT"
"$CHUKS_BIN" run "$BENCH_DIR/chuks_server.chuks" > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_CHUKS "Chuks"; then
    run_bench "Chuks" $PORT_CHUKS "/"
    run_bench "Chuks" $PORT_CHUKS "/json"
fi
stop_server $PID $PORT_CHUKS

# ------ 2. GO ------
echo -e "${BOLD}[2/6] Go (fasthttp)${NC}"
"$BENCH_DIR/go_server" > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_GO "Go"; then
    run_bench "Go" $PORT_GO "/"
    run_bench "Go" $PORT_GO "/json"
fi
stop_server $PID $PORT_GO

# ------ 3. JAVA ------
echo -e "${BOLD}[3/6] Java (HttpServer)${NC}"
cd "$BENCH_DIR"
java JavaServer > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_JAVA "Java"; then
    run_bench "Java" $PORT_JAVA "/"
    run_bench "Java" $PORT_JAVA "/json"
fi
stop_server $PID $PORT_JAVA

# ------ 4. BUN ------
echo -e "${BOLD}[4/6] Bun${NC}"
bun "$BENCH_DIR/bun_server.js" > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_BUN "Bun"; then
    run_bench "Bun" $PORT_BUN "/"
    run_bench "Bun" $PORT_BUN "/json"
fi
stop_server $PID $PORT_BUN

# ------ 5. NODE.JS ------
echo -e "${BOLD}[5/6] Node.js${NC}"
node "$BENCH_DIR/node_server.js" > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_NODE "Node.js"; then
    run_bench "Node.js" $PORT_NODE "/"
    run_bench "Node.js" $PORT_NODE "/json"
fi
stop_server $PID $PORT_NODE

# ------ 6. PYTHON ------
echo -e "${BOLD}[6/6] Python (http.server)${NC}"
python3 "$BENCH_DIR/python_server.py" > /dev/null 2>&1 &
PID=$!
if wait_for_port $PORT_PYTHON "Python"; then
    run_bench "Python" $PORT_PYTHON "/"
    run_bench "Python" $PORT_PYTHON "/json"
fi
stop_server $PID $PORT_PYTHON

# ============================================================
echo ""
echo -e "${BOLD}========================================${NC}"
echo -e "${BOLD}   RESULTS SUMMARY${NC}"
echo -e "${BOLD}========================================${NC}"
echo ""
printf "${BOLD}%-12s %-8s %14s %14s %14s %14s${NC}\n" "Runtime" "Endpoint" "Req/sec" "Avg" "p50" "p99"
echo "------------------------------------------------------------------------"
while IFS= read -r line; do
    name=$(echo "$line" | awk '{print $1}')
    case "$name" in
        Chuks) color=$GREEN ;;
        Go)    color=$CYAN ;;
        *)     color=$NC ;;
    esac
    echo -e "${color}${line}${NC}"
done < "$RESULTS_FILE"
echo ""
echo -e "Results saved to: ${YELLOW}$RESULTS_FILE${NC}"
