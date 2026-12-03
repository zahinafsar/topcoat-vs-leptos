# Topcoat vs Leptos vs Ziex: SSR benchmark

A minimal server-side rendering benchmark for three web frameworks. Each app runs in its own Docker container.

| Framework | Version | Language | Setup |
|---|---|---|---|
| [Topcoat](https://github.com/tokio-rs/topcoat) | 0.12.1 | Rust | `module_router!` with `#[page]` and `#[component]` |
| [Leptos](https://github.com/leptos-rs/leptos) | 0.8.23 | Rust | `leptos_axum` with `leptos_router`, HTML shell and hydration scripts |
| [Ziex](https://ziex.dev) | 0.1.0 | Zig 0.17.0 | File-based router (`app/pages/page.zx`) |

## What is measured

Each app serves `GET /` with the same page: a heading and a list of 1,000 rows. Each row is rendered by a small component (`<li class="item"><span>Item N</span><b>N*3</b></li>`). Every request renders the page from scratch. There is no database and no caching.

## Results

Average of 3 runs:

| App | Req/s | p50 ms | p99 ms | CPU μs/request | Idle RSS | Peak RSS | Page size |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Leptos** | **5,319** | **12.13** | **14.15** | **188.2** | 3.7 MB | 5.8 MB | 56.3 KB |
| Topcoat | 2,200 | 29.29 | 42.28 | 461.7 | 3.8 MB | 7.2 MB | 52.4 KB |
| Ziex | 2,091 | 30.29 | 42.22 | 480.9 | 3.4 MB | 5.3 MB | 52.5 KB |

All requests returned `200 OK`.

Req/s of each run:

| App | Run 1 | Run 2 | Run 3 | Average |
|---|---:|---:|---:|---:|
| Leptos | 5,360 | 5,190 | 5,406 | **5,319** |
| Topcoat | 2,571 | 1,988 | 2,041 | **2,200** |
| Ziex | 2,064 | 1,992 | 2,216 | **2,091** |

- **Leptos** is about 2.4x faster than Topcoat and 2.5x faster than Ziex, and it uses the least CPU per request. Its result is stable across runs (within 4%).
- **Topcoat** is about 5% ahead of **Ziex** on average, which is smaller than the run-to-run noise, so the two are effectively tied (see Caveats).
- Memory use is small for all three (under 8 MB at peak).
- Leptos pages are slightly larger because of its hydration markers and scripts.

## Setup

- Docker Desktop on Apple Silicon, with 2 CPUs and 4 GB of RAM for the Docker VM.
- Each app runs alone in its own container, pinned to 1 CPU (`--cpuset-cpus 1`) with a 512 MB memory limit.
- The load generator, [oha](https://github.com/hatoo/oha), runs in a separate container pinned to the other CPU. It shares the app container's network namespace.
- Load: 64 connections, a 5 s warmup, then 20 s measured.
- Rust apps are built with `--release`, `lto = "fat"` and `codegen-units = 1`. Ziex is built with `--release=fast`, as its own benchmark Dockerfile does.
- CPU time comes from the container's cgroup (`cpu.stat`). Memory is the server process's `VmRSS` (idle) and `VmHWM` (peak).

## Caveats

- **Run-to-run noise.** With no code changes, Topcoat ranged from 1,988 to 2,571 req/s and Ziex from 1,992 to 2,216. The Leptos lead is well outside that noise; the Topcoat and Ziex order is not.
- **Only one CPU per app** because Docker had 2 CPUs. Results on more cores may differ.
- **Many tiny components.** This page stresses per-component overhead. A page with fewer, larger components, or with routing and data loading, can rank the frameworks differently.
- Every framework uses its default allocator and its default client-side extras: Leptos hydration scripts and Ziex's injected client runtime. No client code is loaded during the test, since only the HTML is requested.

## Layout

```
topcoat/   Cargo.toml, Cargo.lock, src/main.rs, Dockerfile
leptos/    Cargo.toml, Cargo.lock, src/main.rs, Dockerfile
ziex/      build.zig, build.zig.zon, app/main.zig, app/pages/page.zx, Dockerfile
bench.sh   builds all images, runs the benchmark, writes results/RESULTS.md
```

## Run it

Requires Docker and Python 3.

```sh
./bench.sh
```

The script builds the images, benchmarks each app in turn and prints the results table. It also writes the table to `results/RESULTS.md`, with oha's raw JSON per app in `results/`.
