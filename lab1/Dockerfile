FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssl \
        ca-certificates \
        coreutils \
        bash \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
CMD ["bash"]
