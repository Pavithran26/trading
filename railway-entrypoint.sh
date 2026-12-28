#!/bin/bash
set -euo pipefail

# Railway mounts persistent volumes after the image is built, so Dockerfile
# ownership on /app/db does not apply to the mounted directory. Fix ownership
# once on first boot, then run OpenAlgo as the unprivileged appuser.
if [ -n "${RAILWAY_VOLUME_MOUNT_PATH:-}" ]; then
    VOLUME_DIR="$RAILWAY_VOLUME_MOUNT_PATH"
    mkdir -p "$VOLUME_DIR"
    PERMISSIONS_MARKER="$VOLUME_DIR/.railway-volume-permissions-v1"

    if [ ! -f "$PERMISSIONS_MARKER" ]; then
        echo "[OpenAlgo] Initializing ownership of the Railway data volume..."
        chown -R appuser:appuser "$VOLUME_DIR"
        chmod 700 "$VOLUME_DIR"
        install -o appuser -g appuser -m 600 /dev/null "$PERMISSIONS_MARKER"
        echo "[OpenAlgo] Railway data volume permissions are ready."
    fi
fi

exec gosu appuser "$@"
