# SSR benchmark: GET / rendering 1,000 component rows

Each app: own container, 1 CPU, 512 MB. Load: oha, 64 connections, 20s after 5s warmup, own CPU.

| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| topcoat | 1,387 | 46.39 | 62.66 | 722.7 | 3.8 | 7.2 | 52.4 | 100.0% |
| leptos | 3,458 | 17.47 | 22.57 | 289.5 | 3.7 | 5.8 | 56.3 | 100.0% |
| ziex | 1,635 | 38.24 | 52.97 | 614.4 | 3.0 | 4.9 | 52.5 | 100.0% |
