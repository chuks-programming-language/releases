#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
#  HTTP Hello-World benchmark: Chuks (native and VM), Bun, Node.js,
#  Java, Go net/http and Python, each on its built-in HTTP server.
#
#  This is the method behind the numbers on the website's HTTP Benchmarks
#  page (/advanced/benchmarks/) and the homepage benchmark card:
#    wrk -t4 -c<N> -d10s http://localhost:9090/   for N = 100 200 300 400 500
#    3 rounds; in each round every runtime runs in turn (start, ~2s idle
#    warmup, the whole concurrency sweep, stop), so runtimes alternate
#    and a slow minute on the machine does not land on one runtime only.
#    The reported cell is the median of the 3 rounds.
#  Before each server starts it checks the 1-minute load average and warns
#  when it is above 3 (--wait-load waits instead, as the published runs did).
#
#  Servers (all GET / -> "Hello, World!", port 9090):
#    Chuks       tests/benchmark_suite/bench_http_server.chuks
#                (native: chuks build; VM: chuks run); in a copy of this
#                folder without the Chuks sources, bench_http_server.chuks
#                next to this script
#    Go          benchmark/go_server_stdlib.go           (net/http)
#    Bun         benchmark/http_hello/bun_bench.js       (Bun.serve)
#    Node.js     benchmark/http_hello/node_bench.js      (node:http)
#    Java        benchmark/http_hello/JavaBench.java     (com.sun.net.httpserver)
#    Python      benchmark/http_hello/py_bench.py        (http.server)
#  The Chuks VM server runs with its default request logging on (to stdout,
#  discarded here); native Chuks binaries log only when asked to.
#
#  Usage:
#    bash benchmark/run_http_benchmark.sh                 # the published run (~20 min)
#    bash benchmark/run_http_benchmark.sh -c 500 -r 1     # quick check: one concurrency, one round
#    bash benchmark/run_http_benchmark.sh --only chuks-aot,bun -c 200
#  Options (each also has an environment variable):
#    -c, --conns LIST     concurrencies, comma or space separated   CONNS   (100,200,300,400,500)
#    -r, --rounds N       rounds                                     ROUNDS  (3)
#    -d, --duration D     wrk duration per run                       DURATION (10s)
#    -t, --threads N      wrk threads                                THREADS (4)
#    --only LIST          runtimes to run, from: chuks-aot chuks-vm bun node java go python
#                                                                    RUNTIMES (all)
#    --wait-load          wait (30s steps) until the 1m load is <= LOAD_MAX instead of warning
#                                                                    WAIT_LOAD=1, LOAD_MAX (3)
#  Chuks: in a source checkout the compiler is built with `make build`;
#  in a copy of this folder alone the `chuks` on PATH is used; CHUKS=path
#  picks one. GO, NODE, BUN, PYTHON, WRK and JAVA_HOME override what is
#  found on PATH.
#  Results: the median table and every round, saved under results/, next to the script.
#  Works on macOS and Linux with bash 3.2 or newer.
# ═══════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHUKS_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SRV="$SCRIPT_DIR/http_hello"
# shellcheck source=lib/http_bench_common.sh
. "$SCRIPT_DIR/lib/http_bench_common.sh"

ALL_RUNTIMES="chuks-aot chuks-vm bun node java go python"
CONNS="${CONNS:-100 200 300 400 500}"
ROUNDS="${ROUNDS:-3}"
DURATION="${DURATION:-10s}"
THREADS="${THREADS:-4}"
RUNTIMES="${RUNTIMES:-$ALL_RUNTIMES}"
GO="${GO:-go}"; NODE="${NODE:-node}"; BUN="${BUN:-bun}"; PYTHON="${PYTHON:-python3}"; WRK="${WRK:-wrk}"

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--conns) CONNS="$2"; shift 2 ;;
        -r|--rounds) ROUNDS="$2"; shift 2 ;;
        -d|--duration) DURATION="$2"; shift 2 ;;
        -t|--threads) THREADS="$2"; shift 2 ;;
        --only) RUNTIMES="$2"; shift 2 ;;
        --wait-load) WAIT_LOAD=1; shift ;;
        -h|--help) awk 'NR>2 && /^# ═/{exit} NR>2{sub(/^# ?/, ""); print}' "$0"; exit 0 ;;
        *) die "unknown option '$1' (see --help)" ;;
    esac
done
CONNS="$(echo "$CONNS" | tr ',' ' ')"
RUNTIMES="$(echo "$RUNTIMES" | tr ',' ' ')"

name_of() {
    case "$1" in
        chuks-aot) echo "Chuks AOT" ;; chuks-vm) echo "Chuks VM" ;; bun) echo "Bun" ;;
        node) echo "Node.js" ;; java) echo "Java" ;; go) echo "Go (net/http)" ;; python) echo "Python 3" ;;
    esac
}

# start_server <key>: starts it in the background from the repo root, sets SERVER_PID.
start_server() {
    cd "$CHUKS_ROOT" || exit 1
    case "$1" in
        chuks-aot) "$AOT_BIN" >/dev/null 2>&1 & ;;
        chuks-vm)  "$CHUKS" run "$HELLO_DIR/$HELLO_SRC" >/dev/null 2>&1 & ;;
        bun)       "$BUN" "$SRV/bun_bench.js" >/dev/null 2>&1 & ;;
        node)      "$NODE" "$SRV/node_bench.js" >/dev/null 2>&1 & ;;
        java)      "$JAVA" $JAVA_NET_OPTS -cp "$SRV" JavaBench >/dev/null 2>&1 & ;;
        go)        "$SCRIPT_DIR/go_stdlib_server" >/dev/null 2>&1 & ;;
        python)    "$PYTHON" "$SRV/py_bench.py" >/dev/null 2>&1 & ;;
    esac
    SERVER_PID=$!
}

# ─── Preflight ────────────────────────────────────────────────────
need_tool "$WRK" "load generation" "macOS: brew install wrk; Debian/Ubuntu: apt install wrk; others: build from https://github.com/wg/wrk"
need_tool curl "readiness checks" "macOS ships it; Debian/Ubuntu: apt install curl"
need_tool awk "result parsing" "install awk (gawk or mawk)"
# shellcheck disable=SC2086
check_runtime_tools $RUNTIMES
if ! command -v lsof >/dev/null 2>&1 && ! command -v fuser >/dev/null 2>&1 && ! command -v ss >/dev/null 2>&1; then
    warn "none of lsof, fuser or ss found: a stray process on port $PORT cannot be stopped, only detected"
fi

# ─── Build ────────────────────────────────────────────────────────
# The Chuks server: tests/benchmark_suite/ in a source checkout, built from the
# repo root as the published runs did; next to this script in a copy of the
# folder without the sources.
if [ -f "$CHUKS_ROOT/tests/benchmark_suite/bench_http_server.chuks" ]; then
    HELLO_DIR="$CHUKS_ROOT"; HELLO_SRC="tests/benchmark_suite/bench_http_server.chuks"
else
    HELLO_DIR="$SCRIPT_DIR"; HELLO_SRC="bench_http_server.chuks"
fi
case " $RUNTIMES " in
    *" chuks-"*)
        [ -f "$HELLO_DIR/$HELLO_SRC" ] || die "Chuks server source not found: $HELLO_DIR/$HELLO_SRC"
        build_chuks ;;
esac
case " $RUNTIMES " in
    *" chuks-aot "*)
        echo "# building the native Chuks server"
        AOT_BIN="$(chuks_build_native "$HELLO_DIR" "$HELLO_SRC")" || die "chuks build $HELLO_SRC failed" ;;
esac
case " $RUNTIMES " in
    *" go "*)
        echo "# building the Go server"
        (cd "$SCRIPT_DIR" && "$GO" build -o go_stdlib_server go_server_stdlib.go) || die "go build go_server_stdlib.go failed" ;;
esac
case " $RUNTIMES " in
    *" java "*)
        echo "# compiling the Java server"
        "$JAVAC" -d "$SRV" "$SRV/JavaBench.java" || die "javac JavaBench.java failed" ;;
esac

# ─── Run ──────────────────────────────────────────────────────────
OUT_DIR="${OUT_DIR:-$SCRIPT_DIR/results}"
mkdir -p "$OUT_DIR" || die "cannot create $OUT_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
RES="$OUT_DIR/http_hello_$STAMP.tsv"
REPORT="$OUT_DIR/http_hello_$STAMP.txt"
: > "$RES"
SERVER_PID=""
trap 'stop_server >/dev/null 2>&1; exit 130' INT TERM

echo
echo "${BOLD}HTTP Hello-World: wrk -t$THREADS -c{$(echo "$CONNS" | tr ' ' ',')} -d$DURATION http://localhost:$PORT/, $ROUNDS round(s), median${NC}"
print_environment $RUNTIMES
echo

# Java's built-in HTTP server leaves Nagle's algorithm on; on Linux every
# keep-alive response then waits ~40 ms for a delayed ACK, so it runs with
# nodelay there. On macOS the flag makes no difference to throughput and, with
# OpenJDK 27, often leaves the server's dispatcher spinning, so it is off.
if [ "$(uname -s)" = "Linux" ]; then JAVA_NET_OPTS="-Dsun.net.httpserver.nodelay=true"; else JAVA_NET_OPTS=""; fi

round=1
while [ "$round" -le "$ROUNDS" ]; do
    for key in $RUNTIMES; do
        name="$(name_of "$key")"
        free_port
        check_load "$name r$round"
        start_server "$key"
        if wait_srv; then
            for c in $CONNS; do
                out="$("$WRK" -t"$THREADS" -c"$c" -d"$DURATION" "http://localhost:$PORT/" 2>&1)"
                rps="$(echo "$out" | awk '/Requests\/sec/{print $2}')"
                echo "$out" | grep -E "Non-2xx|Socket errors" | sed "s/^/  $name c=$c:/" >&2
                [ -n "$rps" ] || echo "${RED}  $name c=$c: wrk reported no result${NC}" >&2
                printf "%s\t%s\t%s\t%s\n" "$round" "$name" "$c" "$rps" | tee -a "$RES"
                sleep 1
            done
        else
            echo "${RED}FAILED to start $name${NC}" >&2
        fi
        stop_server
    done
    round=$((round + 1))
done
echo "# load after: $(load_all)"

{
    echo "HTTP Hello-World: wrk -t$THREADS -c<N> -d$DURATION http://localhost:$PORT/ ; median of $ROUNDS round(s), (rounds counted)"
    print_environment $RUNTIMES
    echo
    report_medians "$RES"
} > "$REPORT"
echo
cat "$REPORT"
echo
echo "Saved: $REPORT"
echo "       $RES"

