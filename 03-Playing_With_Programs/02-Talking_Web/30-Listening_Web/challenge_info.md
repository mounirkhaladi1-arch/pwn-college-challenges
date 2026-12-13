# Challenge Documentation: `listening-web`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `listening-web`
- **Objective:** Run a Flask listener on `localhost:1337` (`server.py`), trigger `/challenge/client` via `solve.sh` to capture the flag from the server log using `grep -o`, and clean up the listener cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & `solve.sh` Lifecycle Fixes

1. **Scoped Process Cleanup (`pkill -f "python3 -u ./server.py"`):** Matching the full invocation string `"python3 -u ./server.py"` in `cleanup()` avoids accidentally killing unrelated processes or the script itself, while `: > "$LOG_FILE"` truncates the log cleanly on each run.
2. **Readiness Check, Client Trigger & Flag Extraction:** Polling `("127.0.0.1", 1337)` ensures the listener accepts connections before `/challenge/client >/dev/null` runs, and `grep -o 'pwn\.college{[^}]*}' "$LOG_FILE" | head -n 1` prints only the captured flag before the `EXIT` trap stops the server.

---

## 💻 Source Implementation (`server.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import os
import flask

app = flask.Flask(__name__)


@app.route("/", methods=["GET"])
def challenge():
    return """
        <html>
          <head><title>Talking Web</title></head>
        <body>
          <h1>Listening</h1>
        </body>
        </html>
    """


app.secret_key = os.urandom(8)
app.run("localhost", 1337)
```

```bash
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
```

---

## 🚀 Execution & Request Workflow

```bash
chmod +x server.py solve.sh
./solve.sh
```
