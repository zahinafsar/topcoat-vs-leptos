# SSR benchmark: GET / rendering 1,000 component rows

Each app: own container, 1 CPU, 512 MB. Load: oha, 64 connections, 20s after 5s warmup, own CPU.

| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| topcoat | 1,887 | 33.04 | 60.89 | 530.0 | 3.8 | 7.3 | 52.4 | 100.0% |
| leptos | 7,872 | 7.61 | 14.86 | 127.0 | 11.1 | 25.1 | 55.5 | 100.0% |
| ziex | 7,328 | 8.58 | 10.83 | 136.5 | 5.7 | 6.0 | 52.8 | 100.0% |
