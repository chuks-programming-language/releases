#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
#  HTTP work-handler benchmark: the same per-request CPU work in Chuks
#  (native and VM), Java, Go net/http, Bun, Node.js and Python.
#
#  This is the method behind the "HTTP Server Throughput" chart on the
#  website's Why Chuks page (/getting-started/why-chuks/):
#    every handler sums (i * i) % 7 for i < 10000, then answers JSON
#    {"result":N}; the servers are the code shown on that page.
#    wrk -t8 -c200 -d8s http://localhost:9090/
#    3 rounds; in each round every runtime runs in turn (start, ~2s idle
#    warmup, one wrk run, stop), so runtimes alternate. The reported value
#    is the median of the 3 rounds.
#  Before each server starts it checks the 1-minute load average and warns
#  when it is above 3 (--wait-load waits instead, as the published runs did).
#  It also reports the server's CPU time per request (user+sys of the server
#  process during the wrk run), which shows how many cores each one used.
#
#  Servers (all in benchmark/http_work/, port 9090):
#    Chuks     work.chuks      (native: chuks build; VM: chuks run)
#    Java      Work.java       (com.sun.net.httpserver, 16-thread pool)
#    Go        work.go         (net/http)
#    Bun       work_bun.js     (Bun.serve)
#    Node.js   work_node.js    (node:http)
#    Python    work.py         (http.server ThreadingHTTPServer)
#  The Chuks VM server runs with its default request logging on (to stdout,
#  discarded here); native Chuks binaries log only when asked to.
#
#  Usage:
#    bash benchmark/run_work_benchmark.sh                 # the published run (~5 min)
#    bash benchmark/run_work_benchmark.sh -r 1            # quick check: one round
#    bash benchmark/run_work_benchmark.sh --only chuks-aot,bun,node
#  Options (each also has an environment variable):
#    -c, --conns LIST     concurrencies, comma or space separated   CONNS   (200)
#    -r, --rounds N       rounds                                     ROUNDS  (3)
#    -d, --duration D     wrk duration per run                       DURATION (8s)
#    -t, --threads N      wrk threads                                THREADS (8)
#    --only LIST          runtimes to run, from: chuks-aot chuks-vm java go bun node python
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
W="$SCRIPT_DIR/http_work"
# shellcheck source=lib/http_bench_common.sh
. "$SCRIPT_DIR/lib/http_bench_common.sh"

ALL_RUNTIMES="chuks-aot chuks-vm java go bun node python"
CONNS="${CONNS:-200}"
ROUNDS="${ROUNDS:-3}"
DURATION="${DURATION:-8s}"
THREADS="${THREADS:-8}"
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
        chuks-aot) echo "Chuks AOT" ;; chuks-vm) echo "Chuks VM" ;; java) echo "Java" ;;
        go) echo "Go (net/http)" ;; bun) echo "Bun" ;; node) echo "Node.js" ;; python) echo "Python" ;;
    esac
}

# start_server <key>: starts it in the background from the repo root, sets SERVER_PID.
start_server() {
    cd "$CHUKS_ROOT" || exit 1
    case "$1" in
        chuks-aot) "$AOT_BIN" >/dev/null 2>&1 & ;;
        chuks-vm)  "$CHUKS" run "$W/work.chuks" >/dev/null 2>&1 & ;;
        java)      "$JAVA" $JAVA_NET_OPTS -cp "$W" Work >/dev/null 2>&1 & ;;
        go)        "$W/work_go" >/dev/null 2>&1 & ;;
        bun)       "$BUN" "$W/work_bun.js" >/dev/null 2>&1 & ;;
        node)      "$NODE" "$W/work_node.js" >/dev/null 2>&1 & ;;
        python)    "$PYTHON" "$W/work.py" >/dev/null 2>&1 & ;;
    esac
    SERVER_PID=$!
}

# ─── Preflight ────────────────────────────────────────────────────
need_tool "$WRK" "load generation" "macOS: brew install wrk; Debian/Ubuntu: apt install wrk; others: build from https://github.com/wg/wrk"
need_tool curl "readiness checks" "macOS ships it; Debian/Ubuntu: apt install curl"
need_tool awk "result parsing" "install awk (gawk or mawk)"
need_tool ps "CPU accounting" "Debian/Ubuntu: apt install procps"
# shellcheck disable=SC2086
check_runtime_tools $RUNTIMES
if ! command -v lsof >/dev/null 2>&1 && ! command -v fuser >/dev/null 2>&1 && ! command -v ss >/dev/null 2>&1; then
    warn "none of lsof, fuser or ss found: a stray process on port $PORT cannot be stopped, only detected"
fi

# ─── Build ────────────────────────────────────────────────────────
case " $RUNTIMES " in *" chuks-"*) build_chuks ;; esac
case " $RUNTIMES " in
    *" chuks-aot "*)
        echo "# building the native Chuks server"
        AOT_BIN="$(chuks_build_native "$W" work.chuks)" || die "chuks build work.chuks failed" ;;
esac
case " $RUNTIMES " in
    *" go "*)
        echo "# building the Go server"
        (cd "$W" && "$GO" build -o work_go work.go) || die "go build work.go failed" ;;
esac
case " $RUNTIMES " in
    *" java "*)
        echo "# compiling the Java server"
        "$JAVAC" -d "$W" "$W/Work.java" || die "javac Work.java failed" ;;
esac

# ─── Run ──────────────────────────────────────────────────────────
OUT_DIR="${OUT_DIR:-$SCRIPT_DIR/results}"
mkdir -p "$OUT_DIR" || die "cannot create $OUT_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
RES="$OUT_DIR/http_work_$STAMP.tsv"
CPU="$OUT_DIR/http_work_cpu_$STAMP.tsv"
REPORT="$OUT_DIR/http_work_$STAMP.txt"
: > "$RES"; : > "$CPU"
SECS="$(dur_secs "$DURATION")"
SERVER_PID=""
trap 'stop_server >/dev/null 2>&1; exit 130' INT TERM

echo
echo "${BOLD}HTTP work handler: wrk -t$THREADS -c{$(echo "$CONNS" | tr ' ' ',')} -d$DURATION http://localhost:$PORT/, $ROUNDS round(s), median${NC}"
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
                t0="$(cpu_seconds "$SERVER_PID")"
                out="$("$WRK" -t"$THREADS" -c"$c" -d"$DURATION" "http://localhost:$PORT/" 2>&1)"
                t1="$(cpu_seconds "$SERVER_PID")"
                rps="$(echo "$out" | awk '/Requests\/sec/{print $2}')"
                n="$(echo "$out" | awk '/requests in/{print $1}')"
                echo "$out" | grep -E "Non-2xx|Socket errors" | sed "s/^/  $name c=$c:/" >&2
                [ -n "$rps" ] || echo "${RED}  $name c=$c: wrk reported no result${NC}" >&2
                printf "%s\t%s\t%s\t%s\n" "$round" "$name" "$c" "$rps" | tee -a "$RES"
                if [ -n "$n" ] && [ "$n" -gt 0 ] 2>/dev/null && [ -n "$t0" ] && [ -n "$t1" ]; then
                    awk -v a="$t0" -v b="$t1" -v n="$n" -v s="$SECS" -v nm="$name" -v r="$round" -v c="$c" \
                        'BEGIN{printf "%s\t%s\t%s\t%.3f\t%.2f\n", r, nm, c, (b-a)*1e6/n, (b-a)/s}' >> "$CPU"
                fi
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
    echo "HTTP work handler: wrk -t$THREADS -c<N> -d$DURATION http://localhost:$PORT/ ; median of $ROUNDS round(s), (rounds counted)"
    print_environment $RUNTIMES
    echo
    echo "Throughput (req/s):"
    report_medians "$RES"
    echo
    echo "Server CPU per request, microseconds (user+sys of the server process / requests):"
    cut -f1-4 "$CPU" | report_medians - "%.1f" "us/request"
    echo
    echo "Average cores busy during the run (server CPU seconds / run seconds):"
    awk -F'\t' '{print $1 "\t" $2 "\t" $3 "\t" $5}' "$CPU" | report_medians - "%.2f" "cores"
    echo
} > "$REPORT"
echo
cat "$REPORT"
echo "Saved: $REPORT"
echo "       $RES"
echo "       $CPU"

