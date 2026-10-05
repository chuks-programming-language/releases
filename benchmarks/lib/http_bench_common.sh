# shellcheck shell=bash
# Shared helpers for run_http_benchmark.sh and run_work_benchmark.sh.
# Sourced, not run. Works with the bash 3.2 that ships with macOS and with
# any newer bash on Linux: no associative arrays, no macOS-only tools without
# a Linux fallback.

PORT=9090            # every benchmark server listens here (hard-coded in the sources)
LOAD_MAX="${LOAD_MAX:-3}"
WAIT_LOAD="${WAIT_LOAD:-0}"
OS_NAME="$(uname -s)"

if [ -t 1 ]; then
    BOLD=$'\033[1m'; RED=$'\033[0;31m'; YELLOW=$'\033[1;33m'; CYAN=$'\033[0;36m'; NC=$'\033[0m'
else
    BOLD=""; RED=""; YELLOW=""; CYAN=""; NC=""
fi

die() { echo "${RED}error:${NC} $*" >&2; exit 1; }
warn() { echo "${YELLOW}warning:${NC} $*" >&2; }

# need_tool <command> <what it is for> <install hint>
need_tool() {
    command -v "$1" >/dev/null 2>&1 || die "'$1' not found on PATH (needed for $2). Install it: $3"
}

# ─── Runtimes and their tools ────────────────────────────────────

# resolve_java sets JAVA and JAVAC. Order: $JAVA_HOME, a working `java` on
# PATH, then (macOS) java_home and Homebrew's keg-only openjdk.
resolve_java() {
    JAVA=""; JAVAC=""
    if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ]; then
        JAVA="$JAVA_HOME/bin/java"; JAVAC="$JAVA_HOME/bin/javac"
    elif java -version >/dev/null 2>&1 && command -v javac >/dev/null 2>&1; then
        JAVA="$(command -v java)"; JAVAC="$(command -v javac)"
    elif [ "$OS_NAME" = "Darwin" ]; then
        local home=""
        home="$(/usr/libexec/java_home 2>/dev/null)" || home=""
        if [ -z "$home" ]; then
            local d
            for d in /opt/homebrew/opt/openjdk*/libexec/openjdk.jdk/Contents/Home /usr/local/opt/openjdk*/libexec/openjdk.jdk/Contents/Home; do
                [ -x "$d/bin/java" ] && home="$d"
            done
        fi
        if [ -n "$home" ] && [ -x "$home/bin/java" ]; then
            JAVA="$home/bin/java"; JAVAC="$home/bin/javac"
        fi
    fi
    [ -n "$JAVA" ] || die "no working JDK found (needed for the Java server). Install one (macOS: brew install openjdk; Debian/Ubuntu: apt install default-jdk; Fedora: dnf install java-latest-openjdk-devel) or set JAVA_HOME."
    command -v "$JAVAC" >/dev/null 2>&1 || die "javac not found next to $JAVA; install a full JDK, not only a JRE, or set JAVA_HOME."
}

# check_runtime_tools <key>... fails clearly when a selected runtime's tool is missing.
check_runtime_tools() {
    local k
    for k in "$@"; do
        case "$k" in
            chuks-aot|chuks-vm|go)
                need_tool "$GO" "building Chuks and the Go server" "https://go.dev/dl/ (macOS: brew install go; Linux: your package manager or go.dev)" ;;
            java) resolve_java ;;
            bun) need_tool "$BUN" "the Bun server" "curl -fsSL https://bun.sh/install | bash (macOS: brew install oven-sh/bun/bun)" ;;
            node) need_tool "$NODE" "the Node.js server" "macOS: brew install node; Linux: nodejs.org or your package manager" ;;
            python) need_tool "$PYTHON" "the Python server" "macOS: brew install python; Debian/Ubuntu: apt install python3" ;;
            *) die "unknown runtime '$k' (known: $ALL_RUNTIMES)" ;;
        esac
    done
}

# build_chuks sets CHUKS: the one named by $CHUKS when set; else, in a Chuks
# source checkout, the compiler built from it with `make build`; else (a copy
# of this folder without the sources) the `chuks` on PATH.
CHUKS_FROM_SOURCE=0
build_chuks() {
    if [ -n "${CHUKS:-}" ]; then
        command -v "$CHUKS" >/dev/null 2>&1 || die "CHUKS=$CHUKS is not an executable"
        echo "# using CHUKS=$CHUKS (not rebuilt)"
    elif [ -f "$CHUKS_ROOT/Makefile" ] && [ -d "$CHUKS_ROOT/cmd/chuks" ]; then
        need_tool make "building the chuks compiler" "macOS: xcode-select --install; Debian/Ubuntu: apt install make"
        echo "# building chuks from $CHUKS_ROOT (make build)"
        (cd "$CHUKS_ROOT" && make build >/dev/null) || die "make build failed in $CHUKS_ROOT"
        CHUKS="$CHUKS_ROOT/chuks"
        CHUKS_FROM_SOURCE=1
    elif command -v chuks >/dev/null 2>&1; then
        CHUKS="$(command -v chuks)"
        echo "# no Chuks source checkout here; using the installed $CHUKS"
    else
        die "no Chuks compiler: run this from a Chuks source checkout, install chuks (https://github.com/chuks-programming-language/releases), or set CHUKS"
    fi
}

# chuks_build_native <dir> <source relative to dir>: runs `chuks build` in dir
# and prints the path of the binary it wrote (build/<name>, or the older
# build/<name>.chuks.bin).
chuks_build_native() {
    local base
    base="$(basename "$2" .chuks)"
    (cd "$1" && "$CHUKS" build "$2" >/dev/null) || return 1
    if [ -x "$1/build/$base" ]; then
        echo "$1/build/$base"
    elif [ -x "$1/build/$base.chuks.bin" ]; then
        echo "$1/build/$base.chuks.bin"
    else
        return 1
    fi
}

# ─── Machine facts ───────────────────────────────────────────────

load_1m() {
    if [ -r /proc/loadavg ]; then
        awk '{print $1}' /proc/loadavg
    else
        sysctl -n vm.loadavg 2>/dev/null | tr -d '{}' | awk '{print $1}'
    fi
}

load_all() {
    if [ -r /proc/loadavg ]; then
        awk '{print $1, $2, $3}' /proc/loadavg
    else
        sysctl -n vm.loadavg 2>/dev/null | tr -d '{}' | awk '{print $1, $2, $3}'
    fi
}

cpu_count() {
    getconf _NPROCESSORS_ONLN 2>/dev/null || nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo "?"
}

cpu_model() {
    local m=""
    if [ "$OS_NAME" = "Darwin" ]; then
        m="$(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
    else
        m="$(awk -F': ' '/^model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null)"
        [ -n "$m" ] || m="$(lscpu 2>/dev/null | awk -F': *' '/^Model name/{print $2; exit}')"
    fi
    echo "${m:-unknown}"
}

machine_model() {
    local m=""
    if [ "$OS_NAME" = "Darwin" ]; then
        m="$(sysctl -n hw.model 2>/dev/null)"
    else
        m="$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null)"
    fi
    echo "${m:-unknown} ($(uname -m))"
}

os_version() {
    if [ "$OS_NAME" = "Darwin" ]; then
        echo "macOS $(sw_vers -productVersion 2>/dev/null) ($(uname -sr))"
    elif [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        echo "$(. /etc/os-release && echo "${PRETTY_NAME:-$NAME}") ($(uname -sr))"
    else
        uname -sr
    fi
}

# check_load <label>: the 1-minute load average before a run. Above
# LOAD_MAX it warns, or with --wait-load waits (the published runs waited).
check_load() {
    local l
    l="$(load_1m)"
    if awk -v l="$l" -v m="$LOAD_MAX" 'BEGIN{exit !(l>m)}'; then
        if [ "$WAIT_LOAD" = "1" ]; then
            while awk -v l="$l" -v m="$LOAD_MAX" 'BEGIN{exit !(l>m)}'; do
                echo "# load $l > $LOAD_MAX before $1, waiting 30s" >&2
                sleep 30
                l="$(load_1m)"
            done
        else
            warn "1-minute load is $l (> $LOAD_MAX) before $1; results may be low. Close other work or pass --wait-load."
        fi
    fi
    echo "# load before $1: $(load_all)"
}

tool_version() {
    # tool_version <label> <command...>: first line of the version output, or "not found"
    local label="$1"; shift
    local v=""
    if [ -n "$1" ] && command -v "$1" >/dev/null 2>&1; then
        v="$("$@" 2>&1 | head -n 1)"
    fi
    printf "  %-10s %s\n" "$label" "${v:-not found}"
}

# print_environment <runtime keys...>
print_environment() {
    echo "Machine:   $(machine_model)"
    echo "CPU:       $(cpu_model), $(cpu_count) logical CPUs"
    echo "OS:        $(os_version)"
    echo "Load now:  $(load_all) (1m 5m 15m)"
    echo "Date:      $(date '+%Y-%m-%d %H:%M %Z')"
    echo "Versions:"
    tool_version chuks "${CHUKS:-}" --version
    if [ "$CHUKS_FROM_SOURCE" = "1" ]; then
        local rev
        rev="$(git -C "$CHUKS_ROOT" rev-parse --short HEAD 2>/dev/null)"
        printf "  %-10s %s\n" "commit" "${rev:-unknown}$(git -C "$CHUKS_ROOT" diff --quiet HEAD 2>/dev/null || echo ' (+ local changes)')"
    fi
    tool_version go "$GO" version
    case " $* " in *" java "*) tool_version java "$JAVA" -version; tool_version javac "$JAVAC" -version ;; esac
    case " $* " in *" node "*) tool_version node "$NODE" --version ;; esac
    case " $* " in *" bun "*) tool_version bun "$BUN" --version ;; esac
    case " $* " in *" python "*) tool_version python "$PYTHON" --version ;; esac
    tool_version wrk sh -c "\"$WRK\" -v 2>&1 | head -n 1"
    tool_version curl curl --version
    printf "  %-10s %s\n" "bash" "$BASH_VERSION"
    echo "Note:      the Chuks VM server runs with its default request logging on (one line"
    echo "           per request to stdout, which this script discards). Native Chuks"
    echo "           binaries log only when the server config says logRequests: true."
}

# ─── Servers ─────────────────────────────────────────────────────

# port_pids: the PIDs listening on $PORT (lsof, else fuser, else ss).
port_pids() {
    if command -v lsof >/dev/null 2>&1; then
        lsof -ti:"$PORT" 2>/dev/null
    elif command -v fuser >/dev/null 2>&1; then
        fuser "$PORT/tcp" 2>/dev/null | tr -s ' ' '\n' | grep -E '^[0-9]+$'
    elif command -v ss >/dev/null 2>&1; then
        ss -ltnpH "sport = :$PORT" 2>/dev/null | grep -oE 'pid=[0-9]+' | cut -d= -f2
    fi
}

port_answers() { curl -s -o /dev/null --max-time 1 "http://localhost:$PORT/"; }

# free_port: kill whatever holds $PORT, then confirm nothing answers there.
free_port() {
    local p
    for p in $(port_pids); do kill -9 "$p" 2>/dev/null; done
    sleep 1
    if port_answers; then
        die "port $PORT is still in use by another process; stop it and rerun"
    fi
}

# wait_srv: wait up to 10s for the server to answer, then 2s of idle warmup.
wait_srv() {
    local n=0
    while ! port_answers; do
        sleep 0.2
        n=$((n + 1))
        [ $n -ge 50 ] && return 1
        kill -0 "$SERVER_PID" 2>/dev/null || return 1
    done
    sleep 2
}

stop_server() {
    [ -n "${SERVER_PID:-}" ] || return 0
    kill "$SERVER_PID" 2>/dev/null
    wait "$SERVER_PID" 2>/dev/null
    SERVER_PID=""
    free_port
}

# cpu_seconds <pid>: user+system CPU seconds the process has used so far.
cpu_seconds() {
    if [ -r "/proc/$1/stat" ]; then
        local tck
        tck="$(getconf CLK_TCK 2>/dev/null || echo 100)"
        # fields after the ")" that ends the command name: utime is 12th, stime 13th
        sed 's/.*) //' "/proc/$1/stat" | awk -v t="$tck" '{printf "%.2f", ($12 + $13) / t}'
    else
        ps -o time= -p "$1" 2>/dev/null | awk -F: '{t=0; for(i=1;i<=NF;i++) t=t*60+$i} END{printf "%.2f", t}'
    fi
}

# dur_secs <wrk duration>: 8s -> 8, 2m -> 120, 1h -> 3600, 10 -> 10
dur_secs() {
    case "$1" in
        *s) echo "${1%s}" ;;
        *m) echo $(( ${1%m} * 60 )) ;;
        *h) echo $(( ${1%h} * 3600 )) ;;
        *) echo "$1" ;;
    esac
}

# ─── Results ─────────────────────────────────────────────────────

# report_medians <tsv|-> [printf format] [unit]: rows
# "round<TAB>name<TAB>conc<TAB>value"; prints the median per runtime and
# concurrency (with the number of rounds it came from), then every round's
# value. The format defaults to %d (req/s, truncated as published).
report_medians() {
    awk -F'\t' -v fmt="${2:-%d}" -v unit="${3:-req/s}" '
    function median(s,   a, n, i, j, t) {
        n = split(s, a, " ")
        for (i = 2; i <= n; i++) { t = a[i]; for (j = i - 1; j >= 1 && a[j] + 0 > t + 0; j--) a[j + 1] = a[j]; a[j + 1] = t }
        if (n % 2) return a[(n + 1) / 2]
        return (a[n / 2] + a[n / 2 + 1]) / 2
    }
    $4 != "" {
        if (!($2 in seen)) { seen[$2] = 1; order[++nn] = $2 }
        if (!($3 in cseen)) { cseen[$3] = 1; cs[++nc] = $3 + 0 }
        k = $2 SUBSEP $3; v[k] = (k in v) ? v[k] " " $4 : $4; cnt[k]++
    }
    END {
        for (i = 2; i <= nc; i++) { t = cs[i]; for (j = i - 1; j >= 1 && cs[j] > t; j--) cs[j + 1] = cs[j]; cs[j + 1] = t }
        printf "%-15s", "runtime"; for (i = 1; i <= nc; i++) printf "%18s", "c=" cs[i]; printf "\n"
        for (r = 1; r <= nn; r++) {
            printf "%-15s", order[r]
            for (i = 1; i <= nc; i++) { k = order[r] SUBSEP cs[i]; if (k in v) printf "%18s", sprintf(fmt " (%d)", median(v[k]), cnt[k]); else printf "%18s", "-" }
            printf "\n"
        }
        printf "\nEvery round (%s):\n", unit
        for (r = 1; r <= nn; r++) for (i = 1; i <= nc; i++) { k = order[r] SUBSEP cs[i]; if (k in v) printf "  %-15s c=%-4s %s\n", order[r], cs[i], v[k] }
    }' "$1"
}
