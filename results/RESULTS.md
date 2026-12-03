# SSR benchmark: GET / rendering 1,000 component rows

Each app: own container, 1 CPU, 512 MB. Load: oha, 64 connections, 20s after 5s warmup, own CPU.

| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| topcoat | 2,571 | 24.54 | 32.11 | 389.6 | 3.8 | 7.3 | 52.4 | 100.0% |
| leptos | 5,360 | 12.07 | 14.18 | 186.7 | 3.6 | 5.8 | 56.3 | 100.0% |
| ziex | 2,064 | 30.27 | 42.00 | 486.3 | 3.4 | 5.3 | 52.5 | 100.0% |
