# Topcoat vs Leptos vs Ziex: SSR benchmark

A minimal server-side rendering (SSR) benchmark of three web frameworks. Each one runs in its own Docker container.

| Framework | Version | Language | Setup |
|---|---|---|---|
| [Topcoat](https://github.com/tokio-rs/topcoat) | 0.12.1 | Rust | `module_router!` with `#[page]` and `#[component]` |
| [Leptos](https://github.com/leptos-rs/leptos) | 0.8.23 | Rust | `leptos_axum` + `leptos_router`, HTML shell with hydration scripts |
| [Ziex](https://ziex.dev) | 0.1.0 | Zig 0.17.0 | File-based router (`app/pages/page.zx`) |

## The test

Each app serves `GET /` with the same page: a heading and a list of 1,000 rows. Each row is rendered by a small component:

```html
<li class="item"><span>Item N</span><b>N*3</b></li>
```

All three loop over `0..1000` inside the template. Every request renders the page from scratch, with no database and no caching.

## Results

| App | Req/s | p50 ms | p99 ms | CPU μs/request | Idle RSS | Peak RSS | Page size |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Leptos** | **3,458** | **17.47** | **22.57** | **289.5** | 3.7 MB | 5.8 MB | 56.3 KB |
| Ziex | 1,635 | 38.24 | 52.97 | 614.4 | 3.0 MB | 4.9 MB | 52.5 KB |
| Topcoat | 1,387 | 46.39 | 62.66 | 722.7 | 3.8 MB | 7.2 MB | 52.4 KB |

All requests returned `200 OK`.

- **Leptos** is the fastest: about 2.1x Ziex and 2.5x Topcoat in requests per second, and it uses the least CPU per request.
- **Ziex** is about 18% faster than **Topcoat** and uses the least memory.
- Memory use is small for all three, under 8 MB at peak.
- Leptos pages are a bit larger because of its hydration markers and scripts.

## Setup

- Docker Desktop on Apple Silicon. The Docker VM has 2 CPUs and 4 GB of RAM.
- All three apps are built and run on `debian:bookworm-slim` (Debian 12) and linked against glibc 2.36.
- Each app runs alone in its own container, pinned to 1 CPU (`--cpuset-cpus 1`) with a 512 MB memory limit.
- The load generator, [oha](https://github.com/hatoo/oha), runs in a separate container pinned to the other CPU and shares the app's network namespace.
- Load: 64 connections, a 5 s warmup, then 20 s measured.
- Builds:
  - Rust: `--release` with `lto = "fat"` and `codegen-units = 1`.
  - Zig: `--release=fast -Dcpu=baseline -Dtarget=<arch>-linux-gnu.2.36`.
- CPU time comes from the container's cgroup (`cpu.stat`). Memory is the server process's `VmRSS` when idle and `VmHWM` at peak.

## Caveats

- **These numbers come from a single run.** With no code changes, results have moved by up to about 30% between runs, depending on how busy the host machine is. Compare apps within the same run only. The Leptos lead has been consistent across runs. Ziex and Topcoat are closer, and their order has changed in earlier runs.
- **One CPU per app,** because Docker had only 2 CPUs. Results on more cores may differ.
- **Many tiny components.** This page stresses per-component overhead. Pages with fewer, larger components, routing or data loading can rank the frameworks differently.
- **Framework defaults are kept.** Each app uses its default memory allocator. Leptos adds hydration scripts and Ziex adds its client runtime. The load test requests only the HTML, so no client code runs.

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

The script builds the images, benchmarks each app in turn and prints the results table. It also saves the table to `results/RESULTS.md` and oha's raw JSON for each app to `results/`.
