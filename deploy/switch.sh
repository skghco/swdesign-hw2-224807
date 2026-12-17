#!/usr/bin/env bash
# 사용법: sudo ./deploy/switch.sh blue|green
set -euo pipefail

TARGET="${1:-}"
case "$TARGET" in
  blue)  PORT=8081 ;;
  green) PORT=8082 ;;
  *) echo "usage: $0 blue|green"; exit 1 ;;
esac

UPSTREAM_FILE=/etc/nginx/seat-upstream.conf
PROXY=http://localhost:8080/health

echo "[1/4] $TARGET(:$PORT) health check"
if ! curl -fsS --max-time 2 "http://localhost:$PORT/health" | grep -q '"status":"ok"'; then
  echo "  -> FAIL: $TARGET is not healthy. switch aborted."
  exit 1
fi
echo "  -> OK"

echo "[2/4] before: $(curl -s $PROXY)"

cp "$UPSTREAM_FILE" "$UPSTREAM_FILE.bak"
echo "server 127.0.0.1:$PORT;" > "$UPSTREAM_FILE"

echo "[3/4] nginx config test & reload"
if ! nginx -t -q; then
  cp "$UPSTREAM_FILE.bak" "$UPSTREAM_FILE"
  echo "  -> FAIL: nginx config error. restored."
  exit 1
fi
nginx -s reload
sleep 0.5

echo "[4/4] after:  $(curl -s $PROXY)"
