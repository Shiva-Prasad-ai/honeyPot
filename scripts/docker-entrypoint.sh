#!/usr/bin/env bash
# =============================================================================
# HoneyTrack - Docker Entrypoint Script
# Initializes runtime scratch paths in /tmp before starting the application.
# =============================================================================
set -euo pipefail

export DATA_DIR="${DATA_DIR:-/tmp/data}"
export DATABASE_PATH="${DATABASE_PATH:-/tmp/honeytrack.db}"
export SSH_HOST_KEY_PATH="${SSH_HOST_KEY_PATH:-/tmp/ssh_keys/ssh_host_key}"

mkdir -p "$DATA_DIR" "$(dirname "$DATABASE_PATH")" "$(dirname "$SSH_HOST_KEY_PATH")" 2>/dev/null || true

if [ ! -f "$SSH_HOST_KEY_PATH" ]; then
    echo "[entrypoint] Generating ephemeral SSH host key at $SSH_HOST_KEY_PATH"
    ssh-keygen -t rsa -b 2048 -f "$SSH_HOST_KEY_PATH" -N "" -q
fi

filtered_args=()
for arg in "$@"; do
    if [ "$arg" = "--demo" ]; then
        if [ "${DEMO_MODE:-false}" = "true" ]; then
            filtered_args+=("$arg")
        else
            echo "[entrypoint] Stripping '--demo' flag; starting in LIVE PRODUCTION mode."
        fi
    else
        filtered_args+=("$arg")
    fi
done

echo "[entrypoint] Starting HoneyTrack on ${DASHBOARD_HOST:-0.0.0.0}:${DASHBOARD_PORT:-8080}..."
exec python main.py "${filtered_args[@]}"
