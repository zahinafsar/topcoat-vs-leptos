FROM alpine:3.22.2 AS build
RUN wget -q https://ziglang.org/download/0.17.0/zig-$(uname -m)-linux-0.17.0.tar.xz && \
    tar -xf zig-*.tar.xz && mv zig-*/ /opt/zig && ln -s /opt/zig/zig /usr/local/bin/zig
WORKDIR /src
COPY build.zig build.zig.zon ./
COPY app app
RUN zig build --release=fast -Dcpu=baseline -Dtarget=$(uname -m)-linux-musl

FROM alpine:3.22.2
WORKDIR /app
COPY --from=build /src/zig-out/bin/bench-ziex /app/bench-ziex
COPY --from=build /src/zig-out/static /app/static
ENV HOST=127.0.0.1 PORT=3000
CMD ["/app/bench-ziex"]
