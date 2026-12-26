FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libasound2 \
    libdbus-1-3 \
    libfontconfig1 \
    libfreetype6 \
    libgl1 \
    libglib2.0-0 \
    libnspr4 \
    libnss3 \
    libsm6 \
    libx11-6 \
    libxcomposite1 \
    libxdamage1 \
    libxext6 \
    libxi6 \
    libxkbcommon0 \
    libxrandr2 \
    libxrender1 \
    libxtst6 \
    && rm -rf /var/lib/apt/lists/*

ARG GOWIN_TARBALL
COPY ${GOWIN_TARBALL} /tmp/gowin.tar.gz

RUN mkdir -p /opt/gowin && \
    tar -xzf /tmp/gowin.tar.gz -C /opt/gowin && \
    rm -f /tmp/gowin.tar.gz

# Locate IDE/bin dynamically across Gowin Education/Standard archive layouts
RUN IDE_BIN="$(find /opt/gowin -maxdepth 4 -type d -name bin -path '*/IDE/bin' | head -n 1)" && \
    ln -s "$IDE_BIN" /opt/gowin_ide_bin

ENV PATH="/opt/gowin_ide_bin:${PATH}"

WORKDIR /workspace
CMD ["gw_sh"]

