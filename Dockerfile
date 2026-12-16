# =============================================================================
# HoneyTrack - Production Container Image
# Serves frontend + backend on 0.0.0.0:8080 as non-root with read-only rootfs
# =============================================================================

FROM python:3.12-slim

USER root

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    HOME=/tmp \
    DATA_DIR=/tmp/data \
    DATABASE_PATH=/tmp/honeytrack.db \
    SSH_HOST_KEY_PATH=/tmp/ssh_keys/ssh_host_key \
    DASHBOARD_HOST=0.0.0.0 \
    DASHBOARD_PORT=8080 \
    HTTP_PORT=8081

# Keep base image packages up to date as root before switching to non-root user
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        gcc \
        libffi-dev \
        openssh-client \
        curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source (secrets/keys/data excluded via .dockerignore)
COPY . .

# Create non-root user (UID 10101), strip any CRLF from entrypoint, and grant read/exec
RUN groupadd --gid 10101 honeytrack && \
    useradd --uid 10101 --gid honeytrack --no-create-home --shell /usr/sbin/nologin honeytrack && \
    sed -i 's/\r$//' /app/scripts/docker-entrypoint.sh && \
    chmod -R a+rX /app && \
    chmod a+rx /app/scripts/docker-entrypoint.sh

USER 10101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8080/login || exit 1

ENTRYPOINT ["/app/scripts/docker-entrypoint.sh"]
CMD []
