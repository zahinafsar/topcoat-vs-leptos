# Topcoat vs Leptos: SSR benchmark

A minimal server-side rendering (SSR) benchmark of two Rust web frameworks. Each app is written the way the framework's docs suggest and uses the framework's defaults: no custom allocator, no runtime tuning, no extra compiler flags.

| Framework | Version | Setup |
|---|---|---|
| [Topcoat](https://github.com/tokio-rs/topcoat) | 0.12.1 | `module_router!` with `#[page]` and `#[component]`, served by `topcoat::start` |
| [Leptos](https://github.com/leptos-rs/leptos) | 0.8.23 | `leptos_router` with `#[component]`, served by `leptos_axum` on `axum` |

## The test

Each app serves `GET /` with the same page: a heading and a list of 1,000 rows. Each row is rendered by a small component:

```html
<li class="item"><span>Item N</span><b>N*3</b></li>
```

Both apps loop over `0..1000` inside the template. Every request renders the page from scratch, with no database and no caching.

## Results

| App | Req/s | p50 ms | p99 ms | CPU μs/request | Idle RSS | Peak RSS | Page size |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Leptos** | **3,347** | **19.34** | **21.15** | **299.3** | **4.0 MB** | **6.2 MB** | 55.5 KB |
| Topcoat | 1,263 | 50.69 | 66.98 | 795.3 | 4.4 MB | 7.7 MB | **52.4 KB** |

All requests returned `200 OK`.

- **Leptos is about 2.7x faster.** It serves 2.65x as many requests per second and uses about 38% of Topcoat's CPU time per request.
- **Leptos has much lower latency.** Its p50 is 2.6x lower and its p99 is about a third of Topcoat's.
- **Memory is close.** Leptos uses slightly less, both idle and at peak.
- **Topcoat's page is smaller** because it adds no hydration markers.

## Setup

- Both apps are built with `cargo build --release` and the default release profile, then run on `debian:bookworm-slim` (Debian 12).
- Both use the default system allocator and Tokio's default multi-threaded runtime.
- Each app runs alone in its own container, pinned to 1 CPU (`--cpuset-cpus 1`) with a 512 MB memory limit.
- The load generator, [oha](https://github.com/hatoo/oha), runs in a separate container pinned to another CPU and shares the app's network namespace.
- Load: 64 connections, a 5 s warmup, then 20 s measured.
- CPU time comes from the container's cgroup (`cpu.stat`). Memory is the server process's `VmRSS` when idle and `VmHWM` at peak.

## Caveats

- **Single run.** Results move between runs depending on how busy the host is. Compare the two apps within the same run only.
- **One CPU per app.** Results on more cores may differ.
- **Many tiny components.** This page stresses per-component overhead. Pages with fewer, larger components, routing or data loading can rank the frameworks differently.
- **HTML only.** Neither app builds or serves client-side code. Leptos runs with only the `ssr` feature, so there is no hydration bundle.
- **Different output.** Leptos puts a `<!>` separator between adjacent text and numbers (`Item <!>N`) and adds hydration markers, so its page is a little larger.

## Layout

```
topcoat/   Cargo.toml, Cargo.lock, src/main.rs, Dockerfile
leptos/    Cargo.toml, Cargo.lock, src/main.rs, Dockerfile
bench.sh   builds both images, runs the benchmark, writes results/RESULTS.md
```

## Run it

Requires Docker and Python 3.

```sh
./bench.sh
```

The script builds the images, benchmarks each app in turn and prints the results table. It also saves the table to `results/RESULTS.md` and oha's raw JSON for each app to `results/`.
