# Challenge Documentation: `http-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-python`
- **Objective:** Inspect `/challenge/server` to locate the `/validate` endpoint and `python3` peer-process check, then automate starting the server, sending a Python `requests.get("http://challenge.localhost/validate")` request via `solve.py`, extracting the flag with `grep -o` inside `solve.sh`, and cleaning up the server process without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Peer Process Verification (`python3`)

1. **Socket Peer Process Inspection (`psutil` & Root-Owned Path Check):** `/challenge/server` resolves the connecting client via `peer_process_of(flask.request.input_stream.fileno())` by matching local/remote socket address pairs and checks `name_of_program_for(...)`—walking parent directories to confirm root ownership and exclude `/home`, `/tmp`, `/var/tmp`, and `/dev/shm` before returning `client_path.stem` (`"python3"`).
2. **Route Target & Server Lifecycle (`/validate` vs. `/`):** Requesting `/` returns `404 Not Found` because the challenge handler is bound to `@app.route("/validate", methods=["GET"])`. Launching `/challenge/server` inside a subshell in `solve.sh` and running `python3 solve.py` satisfies the `"python3"` executable stem check while `pkill -f /challenge/server` prevents port-`80` `ConnectionRefusedError` / bind collisions.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

r = requests.get("http://challenge.localhost/validate")
print(r.text)
```

```bash
#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Run the Python request script and extract only the flag
python3 solve.py | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```

---

## 🚀 Execution & Request Workflow

```bash
chmod +x solve.py solve.sh
./solve.sh
```
