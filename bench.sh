#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

APPS=(topcoat leptos ziex)
WARMUP=5s
DURATION=20s
CONNECTIONS=64

docker build -q -t bench-oha - >/dev/null <<'EOF'
FROM rust:1-bookworm AS build
RUN cargo install oha --locked --root /out
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
COPY --from=build /out/bin/oha /usr/local/bin/oha
EOF

for app in "${APPS[@]}"; do
  echo "building $app"
  docker build -q -t "bench-$app" "$app" >/dev/null
done

status() {
  docker exec "$1" sh -c "grep $2 /proc/1/status" | awk '{print $2}'
}

cpu_usec() {
  docker exec "$1" sh -c 'grep usage_usec /sys/fs/cgroup/cpu.stat' | awk '{print $2}'
}

oha() {
  docker run --rm --network "container:$1" --cpuset-cpus 0 bench-oha \
    oha --no-tui --output-format json -z "$2" -c "$CONNECTIONS" http://127.0.0.1:3000/
}

mkdir -p results
rows=""
for app in "${APPS[@]}"; do
  echo "benchmarking $app"
  docker rm -f "$app" >/dev/null 2>&1 || true
  docker run -d --name "$app" --cpuset-cpus 1 --memory 512m "bench-$app" >/dev/null
  until docker run --rm --network "container:$app" bench-oha curl -fs -o /dev/null http://127.0.0.1:3000/; do
    sleep 0.2
  done
  idle_kb=$(status "$app" VmRSS)
  oha "$app" "$WARMUP" >/dev/null
  cpu_before=$(cpu_usec "$app")
  oha "$app" "$DURATION" > "results/$app.json"
  cpu_after=$(cpu_usec "$app")
  peak_kb=$(status "$app" VmHWM)
  page_bytes=$(docker run --rm --network "container:$app" bench-oha curl -s http://127.0.0.1:3000/ | wc -c)
  docker rm -f "$app" >/dev/null
  rows+=$(python3 - "results/$app.json" "$app" "$((cpu_after - cpu_before))" "$idle_kb" "$peak_kb" "$page_bytes" <<'EOF'
import json, sys
path, app, cpu_usec, idle_kb, peak_kb, page_bytes = sys.argv[1:]
r = json.load(open(path))
total = sum(r["statusCodeDistribution"].values())
ok = r["statusCodeDistribution"].get("200", 0)
p = r["latencyPercentiles"]
print(f"| {app} | {r['summary']['requestsPerSec']:,.0f} | {p['p50'] * 1000:.2f} | {p['p99'] * 1000:.2f} | "
      f"{int(cpu_usec) / total:.1f} | {int(idle_kb) / 1024:.1f} | {int(peak_kb) / 1024:.1f} | "
      f"{int(page_bytes) / 1024:.1f} | {ok / total * 100:.1f}% |")
EOF
)
  rows+=$'\n'
  sleep 3
done

{
  echo "# SSR benchmark: GET / rendering 1,000 component rows"
  echo
  echo "Each app: own container, 1 CPU, 512 MB. Load: oha, $CONNECTIONS connections, $DURATION after $WARMUP warmup, own CPU."
  echo
  echo "| App | Req/s | p50 ms | p99 ms | CPU us/req | Idle RSS MB | Peak RSS MB | Page KB | 200 OK |"
  echo "|---|---:|---:|---:|---:|---:|---:|---:|---:|"
  printf '%s' "$rows"
} > results/RESULTS.md
cat results/RESULTS.md
