# Topcoat vs Leptos vs Ziex: SSR benchmark

A minimal server-side rendering (SSR) benchmark of three web frameworks. Each one runs in its own Docker container.

| Framework | Version | Language | Setup |
|---|---|---|---|
| [Topcoat](https://github.com/tokio-rs/topcoat) | 0.12.1 | Rust | `module_router!` with `#[page]` and `#[component]` |
| [Leptos](https://github.com/leptos-rs/leptos) | 0.8.23 | Rust | `leptos_axum` + `leptos_router`, plain HTML shell |
| [Ziex](https://ziex.dev) | 0.2.0-dev | Zig 0.17.0 | File-based router (`app/pages/page.zx`) |

## The test

Each app serves `GET /` with the same page: a heading and a list of 1,000 rows. Each row is rendered by a small component:

```html
<li class="item"><span>Item N</span><b>N*3</b></li>
```

All three loop over `0..1000` inside the template. Every request renders the page from scratch, with no database and no caching.

## Results

| App | Req/s | p50 ms | p99 ms | CPU μs/request | Idle RSS | Peak RSS | Page size |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Leptos** | **7,872** | **7.61** | 14.86 | **127.0** | 11.1 MB | 25.1 MB | 55.5 KB |
| Ziex | 7,328 | 8.58 | **10.83** | 136.5 | 5.7 MB | **6.0 MB** | 52.8 KB |
| Topcoat | 1,887 | 33.04 | 60.89 | 530.0 | **3.8 MB** | 7.3 MB | 52.4 KB |

All requests returned `200 OK`.

- **Leptos and Ziex are close.** Leptos handles about 7% more requests per second, which is within the run-to-run noise. Ziex has the lower p99 latency.
- **Topcoat is far behind:** Leptos and Ziex each serve about 4x as many requests and use about a quarter of the CPU per request. Topcoat also runs without the build and runtime tuning the other two use (see Setup).
- **Ziex uses the least memory under load.** Leptos has the highest idle and peak memory, mostly because of mimalloc, which reserves memory up front.
- Leptos pages are a bit larger because of its hydration markers.

## Setup

- Docker Desktop on Apple Silicon. The Docker VM has 2 CPUs and 4 GB of RAM.
- All three apps are built and run on `debian:bookworm-slim` (Debian 12).
- Each app runs alone in its own container, pinned to 1 CPU (`--cpuset-cpus 1`) with a 512 MB memory limit.
- The load generator, [oha](https://github.com/hatoo/oha), runs in a separate container pinned to the other CPU and shares the app's network namespace.
- Load: 64 connections, a 5 s warmup, then 20 s measured.
- Builds and runtime:

| App | Build | Allocator | Runtime |
|---|---|---|---|
| Topcoat | `--release`, `lto = "fat"`, `codegen-units = 1`, generic CPU | glibc malloc | Tokio multi-threaded |
| Leptos | `--release`, `lto = "fat"`, `codegen-units = 1`, `-C target-cpu=native` | mimalloc | Tokio `current_thread` |
| Ziex | `zig build zx -- build --release=fast`, native CPU | Ziex default | Ziex default |

- CPU time comes from the container's cgroup (`cpu.stat`). Memory is the server process's `VmRSS` when idle and `VmHWM` at peak.

## Caveats

- **These numbers come from a single run.** With no code changes, results move by up to about 20% between runs, depending on how busy the host machine is. Compare apps within the same run only. Leptos and Ziex trade first place between runs. Topcoat is consistently last.
- **Tuning is not equal.** Leptos and Ziex are built for the native CPU, and Leptos also uses mimalloc and a single-threaded runtime. Topcoat uses its defaults. Native CPU builds only run on CPUs like the one that built the image.
- **One CPU per app,** because Docker had only 2 CPUs. Results on more cores may differ.
- **Many tiny components.** This page stresses per-component overhead. Pages with fewer, larger components, routing or data loading can rank the frameworks differently.
- **HTML only.** Leptos serves the page without hydration scripts. Ziex adds its client runtime. The load test requests only the HTML, so no client code runs.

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
