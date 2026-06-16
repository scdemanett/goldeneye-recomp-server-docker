#!/bin/sh
set -e

BIND_IP="${BIND_IP:-0.0.0.0}"
PORT="${PORT:-31000}"

exec ge_server "$BIND_IP" "$PORT"
