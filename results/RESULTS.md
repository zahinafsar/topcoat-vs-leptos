# SSR benchmark: GET / rendering 1,000 component rows

Each app: own container, 1 CPU, 512 MB. Load: oha, 64 connections, 20s after 5s warmup, own CPU.

| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| topcoat | 1,263 | 50.69 | 66.98 | 795.3 | 4.4 | 7.7 | 52.4 | 100.0% |
| leptos | 3,347 | 19.34 | 21.15 | 299.3 | 4.0 | 6.2 | 55.5 | 100.0% |
