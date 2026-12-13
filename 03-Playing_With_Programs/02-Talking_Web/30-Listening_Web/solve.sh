#!/bin/bash
set -euo pipefail

LOG_FILE="/tmp/listening_server.log"

cleanup() {
    pkill -f "python3 -u ./server.py" 2>/dev/null || true
}
trap cleanup EXIT

: > "$LOG_FILE"
python3 -u ./server.py >"$LOG_FILE" 2>&1 &

for _ in $(seq 1 30); do
    if python3 -c 'import socket; s = socket.create_connection(("127.0.0.1", 1337), timeout=0.2); s.close()' 2>/dev/null; then
        break
    fi
    sleep 0.1
done

/challenge/client >/dev/null
grep -o 'pwn\.college{[^}]*}' "$LOG_FILE" | head -n 1
