# Challenge Documentation: `http-host-header-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-host-header-python`
- **Objective:** Inspect `/challenge/server` to identify the `/challenge` route, `SERVER_NAME = "pwn.college:80"`, and `python3` peer-process verification, then send a Python `requests.get` request to `http://challenge.localhost/challenge` with `headers={"Host": "pwn.college"}` via `solve.py`, extract the flag with `grep -o` in `solve.sh`, and clean up the server process without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & `SERVER_NAME` / `Host` Header Validation

1. **Flask `SERVER_NAME` Matching (`pwn.college:80` vs. `Host` Header):** `/challenge/server` sets `app.config["SERVER_NAME"] = "pwn.college:80"` and binds `app.run("challenge.localhost", 80)` on `/challenge`. Connecting to `http://challenge.localhost/challenge` while explicitly passing `headers={"Host": "pwn.college"}` satisfies the host check while routing to `/challenge`.
2. **Peer Process Verification & Automated Lifecycle:** As in `http-python`, `/challenge/server` checks `name_of_program_for(peer_process_of(flask.request.input_stream.fileno()))` for `"python3"`. `solve.sh` manages server startup and `pkill` cleanup around `python3 solve.py | grep -o 'pwn\.college{[^}]*}'`.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

r = requests.get("http://challenge.localhost/challenge", headers={"Host": "pwn.college"})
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
