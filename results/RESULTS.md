# SSR benchmark: GET / rendering 1,000 component rows

Each app: own container, 1 CPU, 512 MB. Load: oha, 64 connections, 20s after 5s warmup, own CPU.

| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| topcoat | 2,041 | 31.61 | 36.97 | 491.0 | 3.8 | 7.2 | 52.4 | 100.0% |
| leptos | 5,406 | 11.95 | 13.36 | 185.0 | 3.7 | 5.7 | 56.3 | 100.0% |
| ziex | 2,216 | 28.00 | 41.38 | 452.7 | 3.5 | 5.3 | 52.5 | 100.0% |
