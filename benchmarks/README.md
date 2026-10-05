# Chuks benchmarks

This folder holds the scripts behind the HTTP numbers published on the Chuks website, so anyone can rerun them on their own machine. Both scripts run every server on the same host as the load generator, on port 9090, one server at a time.

## The two HTTP benchmarks

| Script | What it measures | Website page |
| --- | --- | --- |
| `run_work_benchmark.sh` | Throughput when every request does real CPU work: the handler sums `(i * i) % 7` for `i < 10000`, then answers `{"result":N}`. Shows which runtimes spread request work over every core. Also reports the server's CPU time per request. | Why Chuks, "HTTP Server Throughput" chart (`/getting-started/why-chuks/`) |
| `run_http_benchmark.sh` | Raw HTTP stack overhead: `GET /` answering `Hello, World!`, at 100 to 500 connections. | HTTP Benchmarks (`/advanced/benchmarks/`) and the homepage benchmark card (the c=500 column) |

Method, the same in both:

- `wrk` drives load: work handler `wrk -t8 -c200 -d8s`, Hello-World `wrk -t4 -c<N> -d10s` for N = 100, 200, 300, 400, 500.
- 3 rounds. In each round every runtime runs in turn: start the server, wait for it to answer, give it 2 seconds idle, run `wrk`, stop it, confirm port 9090 is free. Runtimes alternate, so a noisy minute does not land on one runtime only.
- The reported number is the median of the 3 rounds. Every round's value is printed too.
- Before each server starts, the 1-minute load average is checked. Above 3 the script warns; `--wait-load` makes it wait instead, as the published runs did.
- The output starts with the machine, OS, CPU count and the version of every tool, and the full report is saved under `results/`, next to the scripts.

Runtimes: Chuks native (`chuks build`), Chuks VM (`chuks run`), Go `net/http`, Java `com.sun.net.httpserver`, Bun `Bun.serve`, Node.js `node:http` and Python `http.server`. Each uses the server that ships with the runtime, no framework.

The Chuks VM server runs with its default request logging on (one line per request to stdout, which the scripts discard). Native Chuks binaries log only when the server config sets `logRequests: true`. The scripts say this in their output as well.

## Running

From the repository root:

```bash
bash benchmark/run_work_benchmark.sh     # work handler, about 5 minutes
bash benchmark/run_http_benchmark.sh     # Hello-World sweep, about 20 minutes
```

Each script builds the `chuks` compiler from this checkout (`make build`), builds the native Chuks and Go servers, and compiles the Java server before it starts. Copied out of the source tree (this folder alone, with `lib/`, `http_work/`, `http_hello/` and a copy of `bench_http_server.chuks` next to the scripts), they use the `chuks` installed on `PATH` instead. `CHUKS=/path/to/chuks` picks a compiler in either case.

Quick checks:

```bash
bash benchmark/run_http_benchmark.sh -c 500 -r 1             # one concurrency, one round
bash benchmark/run_work_benchmark.sh -r 1 --only chuks-aot,bun,node
CONNS=200 ROUNDS=1 bash benchmark/run_http_benchmark.sh      # the same through env vars
```

Options (both scripts, `--help` prints them): `-c/--conns`, `-r/--rounds`, `-d/--duration`, `-t/--threads`, `--only` (runtimes from `chuks-aot chuks-vm go java bun node python`), `--wait-load`. Tool overrides: `CHUKS`, `GO`, `NODE`, `BUN`, `PYTHON`, `WRK`, `JAVA_HOME`. `LOAD_MAX` changes the load threshold, `OUT_DIR` the results folder.

For numbers worth comparing, close other work first: browsers, builds, indexers. The client and servers share the machine, so anything else running shows up in the results.

## Prerequisites

Every run needs `bash` (3.2 or newer), `wrk`, `curl`, `awk` and Go (native Chuks builds and the Go server use it), `make` when building Chuks from source, plus the runtimes you select. One of `lsof`, `fuser` or `ss` is used to stop a stray process on port 9090. A missing tool stops the script with the name of the tool and how to install it.

macOS (Homebrew):

```bash
brew install wrk go node oven-sh/bun/bun python openjdk
```

Homebrew's `openjdk` is not on `PATH` by default; the script finds it, or set `JAVA_HOME`. macOS ships `python3` 3.9 in `/usr/bin`; put Homebrew's first on `PATH`, or set `PYTHON`, to test a current Python.

Debian / Ubuntu:

```bash
sudo apt install wrk curl make golang default-jdk nodejs python3 lsof
curl -fsSL https://bun.sh/install | bash
```

Distribution Go and Node.js packages are often old; the versions from go.dev and nodejs.org are closer to what the website used. Fedora and others: the same tools from your package manager, or `wrk` built from https://github.com/wg/wrk.

## Server sources

| Runtime | Work handler | Hello-World |
| --- | --- | --- |
| Chuks (native and VM) | `http_work/work.chuks` | `../tests/benchmark_suite/bench_http_server.chuks` |
| Go | `http_work/work.go` | `go_server_stdlib.go` |
| Java | `http_work/Work.java` | `http_hello/JavaBench.java` |
| Bun | `http_work/work_bun.js` | `http_hello/bun_bench.js` |
| Node.js | `http_work/work_node.js` | `http_hello/node_bench.js` |
| Python | `http_work/work.py` | `http_hello/py_bench.py` |

The work handlers are the code shown on the Why Chuks page. The Python work server also turns off `http.server`'s per-request log line, as the Hello-World one does.

## Other scripts here

The other `run_*.sh` scripts and the subfolders (`fib_benchmark/`, `nbody/`, `warm/` and so on) are compute and older HTTP benchmarks; they are not the source of the HTTP numbers above.

## Server settings

- **Java** runs with `-Dsun.net.httpserver.nodelay=true` on Linux. With the JDK defaults,
  `com.sun.net.httpserver` leaves Nagle's algorithm on and writes headers and body
  separately, so on Linux every keep-alive response waits for the client's delayed
  ACK (about 40 ms) and Java measures a few thousand requests a second. The flag is
  what a Java developer would set for a request/response server. On macOS it makes
  no difference to throughput and, with OpenJDK 27, often leaves the server's
  dispatcher spinning, so the scripts leave it off there.
- **Python** servers listen with a backlog of 1024 (`socketserver`'s default of 5
  drops connections under load), and the hello server reuses its address. `wrk`
  reports one socket read error per Python request: `http.server` speaks HTTP/1.0
  and closes each connection after the response; the numbers count completed
  responses.
