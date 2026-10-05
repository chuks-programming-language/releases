# Chuks Programming Language

<p align="center">
  <img src="chuks-banner.png" alt="Chuks Programming Language" width="100%" />
</p>

<p align="center">
  <strong>Write it like a script. Ship it as a native binary.</strong><br/>
  A statically typed language with a bytecode VM, a native compiler, an HTTP server and structured concurrency, all in one binary.
</p>

<p align="center">
  <a href="https://chuks.org">Website</a> · <a href="https://chuks.org/getting-started/installation/">Installation</a> · <a href="https://chuks.org/getting-started/why-chuks/">Why Chuks?</a> · <a href="https://registry.chuks.org">Packages</a> · <a href="https://github.com/chuks-programming-language/releases/releases">Downloads</a>
</p>

---

## What is Chuks?

Chuks pairs the feel of a scripting language with the speed of a compiled one. The same source runs on a bytecode VM while you develop (`chuks run`) and compiles to a single native binary for production (`chuks build`).

Its built-in HTTP server was the fastest Hello-World server we measured on both macOS and Linux: **286,021 requests/sec on a Mac mini, 811,942 on Linux**, with the same code and no framework.

```chuks
import { createServer, Request, Response } from "std/http"

var app = createServer();

app.get("/", function(req: Request, res: Response) {
    res.send("Hello, World!")
})

app.listen(9000)
```

### Key Features

- **Two backends that always agree.** `chuks run` for development, `chuks build` for a production binary. Every commit runs every test program on both and compares the output, and every night thousands of generated programs that cross the language's features run the same way, so a program means the same thing in both modes.
- **An HTTP server built for throughput.** The native binary runs a handler directly on the event loop when the compiler proves it never waits, and moves a busy route to a worker pool on its own.
- **Static types without the ceremony.** Errors are caught at compile time; arrows take their parameter types from where they land; values crossing `any` are checked where they land.
- **Structured concurrency.** `spawn` and `await`, with tasks cancelled along with their parent, and a dropped task's failure always reported.
- **An AI and data stack.** Agents, retrieval-augmented generation, an embedded vector store, embeddings, DuckDB, Polars, XGBoost and LightGBM, as packages. See [AI & Data](https://chuks.org/ai-data/) on the website.
- **Calls into C and Rust**, for the libraries you already rely on.
- **A package manager with supply-chain checks.** `chuks add`, `chuks install` and `chuks publish`, with semver constraints, declared permissions and reviewed publishes. Browse packages on the [Chuks package registry](https://registry.chuks.org).
- **One binary to deploy.** No runtime, no dependencies, and the standard library (HTTP, JSON, crypto, JWT, database drivers, file system and more) built in.
- **Editor support.** A VS Code extension with go-to-definition, find references, rename and inlay hints.

### Performance

Hello-World HTTP throughput at 500 connections, requests per second, higher is better. Each
runtime uses the server it ships with, no framework. Median of 3 rounds, Chuks 0.2.0-rc.3,
October 2026.

| Runtime         | macOS (Mac mini, M5 Pro) | Linux (16 vCPU VM, same Mac) |
| --------------- | -----------------------: | ---------------------------: |
| **Chuks native** |             **286,021** |                  **811,942** |
| Chuks VM        |                  231,463 |                      459,456 |
| Go (net/http)   |                   96,782 |                      731,986 |
| Java            |                   52,535 |                      306,565 |
| Bun             |                  160,053 |                      183,839 |
| Node.js         |                  142,117 |                      111,686 |
| Python 3        |                   21,564 |                       16,306 |

Chuks native leads on both platforms, the VM is second on macOS, and the native binary is
ahead of every other runtime at every concurrency tested, from 100 to 500 connections.

With real CPU work in every request (Linux), Chuks native serves 487,839 req/s: 1.9× Java,
5.5× Bun and 6.8× Node.js, using the least CPU per request of any multi-core server (17.8 µs).
Go's `net/http` serves 4% more there (507,363 req/s), at 18.8 µs per request.

The full tables, the method and the machine details are on the
[benchmarks page](https://chuks.org/advanced/benchmarks/). The scripts that produce them are
in [`benchmarks/`](benchmarks/), so you can rerun them on your own machine.

---

## Downloads

| Platform | Architecture          | File                                                                                                                                     |
| -------- | --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| macOS    | Apple Silicon (ARM64) | [`chuks-darwin-arm64.tar.gz`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-darwin-arm64.tar.gz) |
| macOS    | Intel (x86_64)        | [`chuks-darwin-amd64.tar.gz`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-darwin-amd64.tar.gz) |
| Linux    | x86_64                | [`chuks-linux-amd64.tar.gz`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-linux-amd64.tar.gz)   |
| Linux    | ARM64                 | [`chuks-linux-arm64.tar.gz`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-linux-arm64.tar.gz)   |
| Windows  | x86_64                | [`chuks-windows-amd64.zip`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-windows-amd64.zip)     |

## Quick Install

### macOS / Linux

```bash
# macOS Apple Silicon
curl -L https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-darwin-arm64.tar.gz | tar xz
cd chuks-darwin-arm64 && ./scripts/install.sh

# macOS Intel
curl -L https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-darwin-amd64.tar.gz | tar xz
cd chuks-darwin-amd64 && ./scripts/install.sh

# Linux x86_64
curl -L https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-linux-amd64.tar.gz | tar xz
cd chuks-linux-amd64 && ./scripts/install.sh

# Linux ARM64
curl -L https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-linux-arm64.tar.gz | tar xz
cd chuks-linux-arm64 && ./scripts/install.sh
```

### Windows

1. Download [`chuks-windows-amd64.zip`](https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-windows-amd64.zip)
2. Extract the ZIP and move `chuks.exe` to a folder such as `%USERPROFILE%\chuks\bin\`
3. Add the folder to your System PATH:
   - Search for **"Edit the system environment variables"** in the Start menu
   - Click **Environment Variables**
   - Under **User variables**, find `Path` and click **Edit**
   - Click **New** and add `%USERPROFILE%\chuks\bin`
   - Click **OK** to save

Or via PowerShell:

```powershell
Invoke-WebRequest -Uri "https://github.com/chuks-programming-language/releases/releases/latest/download/chuks-windows-amd64.zip" -OutFile chuks.zip
Expand-Archive chuks.zip -DestinationPath "$env:USERPROFILE\chuks"
$env:Path += ";$env:USERPROFILE\chuks\chuks-windows-amd64"
```

### Pre-release

The newest release candidate is opt-in. With Chuks already installed:

```bash
chuks upgrade --prerelease
```

Or install it fresh:

```bash
curl -fsSL https://raw.githubusercontent.com/chuks-programming-language/releases/main/install.sh | CHUKS_PRERELEASE=1 bash
```

A plain `chuks upgrade` stays on the latest stable release.

### Verify

Open a new terminal and run:

```bash
chuks --version
```

## What's in the Archive

Each release archive contains:

- **`chuks`** (or `chuks.exe` on Windows): the CLI, with the VM, the native compiler and every standard library module built in.
- **`scripts/install.sh`**: the installer (macOS and Linux).

A single binary is all you need. No runtime dependencies, no separate standard library install.

## All Releases

See the [Releases page](https://github.com/chuks-programming-language/releases/releases) for all versions.

## Editor Support

For the best development experience, install the official [Chuks VS Code extension](https://marketplace.visualstudio.com/items?itemName=Chuks.chuks). It provides syntax highlighting, code completion, hover documentation, and direct CLI integration.

## Learn More

- [Official Website](https://chuks.org)
- [Package Registry](https://registry.chuks.org)
- [Installation Guide](https://chuks.org/getting-started/installation/)
- [Hello World](https://chuks.org/getting-started/hello-world/)
- [Language Guide](https://chuks.org/guide/program-structure/)
- [Standard Library](https://chuks.org/stdlib/overview/)
- [Why Chuks?](https://chuks.org/getting-started/why-chuks/)

## Contributing

The compiler is private and invitation-only, but the ecosystem is open to everyone.
The best ways to contribute are building and publishing packages, filing detailed bug
reports, and engaging with the community. See [CONTRIBUTING.md](CONTRIBUTING.md) for the
full guide and how invitations work.

## License

See the [Chuks website](https://chuks.org) for license details.
