# syntax=docker/dockerfile:1

# ---- Build stage ----
FROM debian:bookworm-slim AS builder

# Pin to a specific upstream commit for reproducible builds.
# Bump this SHA (or set to a tag/branch) when you want to pick up
# upstream changes, then push to trigger a fresh image build.
ARG UPSTREAM_REF=225c64eede97e7bfec977d63bcb0cc9454bf30d7

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    cmake \
    make \
    g++ \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

RUN git clone https://github.com/SunJaycy/GoldenEye-Recomp-Server.git . \
    && git checkout "${UPSTREAM_REF}"

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --config Release

# ---- Runtime stage ----
FROM debian:bookworm-slim

ARG UPSTREAM_REF=225c64eede97e7bfec977d63bcb0cc9454bf30d7
LABEL org.opencontainers.image.source="https://github.com/scdemanett/goldeneye-recomp-server-docker" \
      io.goldeneye.upstream.ref="${UPSTREAM_REF}"

RUN useradd -r -s /bin/false geserver

COPY --from=builder /build/build/ge_server /usr/local/bin/ge_server
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/ge_server

USER geserver

# Default listen port; override at runtime with the PORT env var.
EXPOSE 31000/udp

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
