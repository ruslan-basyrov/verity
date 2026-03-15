# Start from r-ver, which natively supports both linux/amd64 and linux/arm64
FROM rocker/r-ver:4.5.0

# Expose the built-in Docker argument that detects your CPU architecture (amd64 or arm64)
ARG TARGETARCH

# Install required system dependencies (needed to compile tidyverse packages)
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-venv python3-pip \
    curl ca-certificates \
    libxml2-dev libssl-dev libcurl4-openssl-dev libfontconfig1-dev \
    libharfbuzz-dev libfribidi-dev libfreetype6-dev libpng-dev \
    libtiff5-dev libjpeg-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# `tidyverse` (R library)
RUN install2.r --error --skipinstalled tidyverse

# Download and install Quarto natively based on your CPU architecture
RUN QUARTO_VERSION="1.9.0" && \
    if [ "$TARGETARCH" = "arm64" ]; then QUARTO_ARCH="linux-arm64"; else QUARTO_ARCH="linux-amd64"; fi && \
    curl -LO "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-${QUARTO_ARCH}.deb" && \
    dpkg -i "quarto-${QUARTO_VERSION}-${QUARTO_ARCH}.deb" && \
    rm "quarto-${QUARTO_VERSION}-${QUARTO_ARCH}.deb"

# Download and install Julia natively based on your CPU architecture
RUN JULIA_VERSION="1.12.0" && \
    if [ "$TARGETARCH" = "arm64" ]; then \
        JULIA_ARCH="aarch64"; JULIA_DIR="aarch64"; \
    else \
        JULIA_ARCH="x86_64"; JULIA_DIR="x64"; \
    fi && \
    curl -L "https://julialang-s3.julialang.org/bin/linux/${JULIA_DIR}/${JULIA_VERSION%.*}/julia-${JULIA_VERSION}-linux-${JULIA_ARCH}.tar.gz" | tar -xz -C /opt/ && \
    ln -s /opt/julia-${JULIA_VERSION}/bin/julia /usr/local/bin/julia

# `uv` environment manager for Python
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR="/usr/local/bin" sh

# Install IJulia globally for Quarto support
RUN julia -e 'using Pkg; Pkg.add("IJulia")'

WORKDIR /workspace
