#!/usr/bin/env bash
set -euo pipefail

cd /opt/stacks/apps/audiomuseai

CONTAINER=audiomuse-postgres-gateway
NETWORK=audiomuseai_default
BIND_IP=192.0.2.10

if ! ip -4 -o addr show | awk '{print $4}' |
    cut -d/ -f1 | grep -Fxq "$BIND_IP"; then
    echo "Deferred: LAN address unavailable"
    exit 0
fi

docker info >/dev/null 2>&1 || exit 0

STATE=$(docker inspect "$CONTAINER" \
    --format '{{.State.Status}}' 2>/dev/null || true)

ATTACHED=$(docker inspect "$CONTAINER" \
    --format '{{with index .NetworkSettings.Networks "audiomuseai_default"}}{{.IPAddress}}{{end}}' \
    2>/dev/null || true)

if [[ "$STATE" == "running" && -n "$ATTACHED" ]]; then
    exit 0
fi

echo "Recovering PostgreSQL gateway"

docker compose up -d \
    --pull never \
    --no-deps \
    --force-recreate \
    postgres-gateway

echo "Gateway reconciliation complete"
