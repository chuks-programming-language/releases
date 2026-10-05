# Benchmark Results

This document presents the results of a recursive Fibonacci function (`fib(38)`) benchmarked across different languages to test function call overhead and recursion speed.

## Results Table

| Language | Environment | Execution Time (Real) | User Time | Sys Time |
| :------- | :---------- | :------------------ | :-------- | :------- |
| **Java** | `javac / java` | **0.068s** | 0.058s | 0.007s |
| **Go** | `go build / ./` | **0.131s** | 0.085s | 0.002s |
| **Bun.js** | `bun` | **0.147s** | 0.139s | 0.007s |
| **Node.js**| `node` | **0.258s** | 0.248s | 0.007s |
| **Python** | `python3` | **3.345s** | 3.321s | 0.019s |
| **Chuks** | `chuks run` | **6.367s** | 6.353s | 0.015s |

*Times are calculated using the UNIX `time` utility. The metric compared is "real" elapsed time.*

## Observations

1.  **Java** performed the fastest, likely due to HotSpot JIT compiling the tight recursive loop effectively.
2.  **Go**, a compiled language, was also extremely fast but came in second.
3.  **JavaScript (Bun & Node)**: V8 and JavaScriptCore engines are heavily optimized for Javascript code. Bun was slightly faster than Node.js.
4.  **Python** is an interpreted language and naturally slower, especially for heavy recursion.
5.  **Chuks** is currently the slowest in this benchmark when running via `chuks run` (VM interpretation). To improve these numbers, consider focusing optimization efforts on function call overhead, VM dispatch loop speed, or implementing AOT compilation/JIT.
