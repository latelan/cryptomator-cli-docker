FROM debian:bookworm-slim

ARG TARGETARCH
ARG RELEASE_TAG

WORKDIR /app

RUN case "${TARGETARCH}" in \
        "amd64") ARCH_SUFFIX="linux-x64" ;; \
        "arm64") ARCH_SUFFIX="linux-aarch64" ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        unzip \
        fuse3 \
        libfuse3-3 \
        procps \
    && wget -O /tmp/cryptomator-cli.zip "https://github.com/cryptomator/cli/releases/download/${RELEASE_TAG}/cryptomator-cli-${RELEASE_TAG}-${ARCH_SUFFIX}.zip" \
    && unzip /tmp/cryptomator-cli.zip -d /app \
    && rm /tmp/cryptomator-cli.zip \
    && chmod +x /app/cryptomator-cli/bin/cryptomator-cli \
    && apt-get purge -y --auto-remove ca-certificates wget unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /mnt/vault

ENV PATH="/app/cryptomator-cli/bin:${PATH}"

ENTRYPOINT ["/app/cryptomator-cli/bin/cryptomator-cli"]
CMD ["--help"]
