FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libfontconfig1 \
    libfreetype6 \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libx11-6 \
    libxext6 \
    libxi6 \
    libxrender1 \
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
