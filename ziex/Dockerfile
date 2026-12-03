FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends wget xz-utils ca-certificates && rm -rf /var/lib/apt/lists/*

ARG ZIG_VERSION=0.17.0
ARG ZIG_MIRRORS="https://zigmirror.com https://pkg.machengine.org/zig https://zig.linus.dev/zig https://ziglang.org/download/${ZIG_VERSION}"
RUN set -e; f="zig-$(uname -m)-linux-${ZIG_VERSION}.tar.xz"; \
    for m in $ZIG_MIRRORS; do \
      echo "fetching $m/$f"; \
      if wget -q -O "$f" "$m/$f?source=bench-docker" && tar -tJf "$f" >/dev/null 2>&1; then ok=1; break; fi; \
      rm -f "$f"; \
    done; \
    [ -n "$ok" ] || { echo "all zig mirrors failed" >&2; exit 1; }; \
    tar -xf "$f" && rm "$f" && mv zig-*/ /opt/zig && ln -s /opt/zig/zig /usr/local/bin/zig
WORKDIR /src
COPY build.zig build.zig.zon ./
COPY app app
RUN zig build zx -- build --release=fast

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=build /src/zig-out/bin/bench-ziex /app/bench-ziex
COPY --from=build /src/zig-out/static /app/static
ENV HOST=127.0.0.1 PORT=3000
CMD ["/app/bench-ziex"]
