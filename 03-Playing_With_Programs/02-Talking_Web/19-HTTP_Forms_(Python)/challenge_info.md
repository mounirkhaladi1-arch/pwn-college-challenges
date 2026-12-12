# Challenge Documentation: `http-forms-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-forms-python`
- **Objective:** Send a `POST` request with form parameter `auth_key=ohpwhcfd` to `http://challenge.localhost/trial` via `requests.post` in `solve.py`, extract the flag with `grep -o` in `solve.sh`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & `requests.post(..., data=...)`

1. **Form Parameter Key (`auth_key`):** `/challenge/server` checks `flask.request.form.get("auth_key", None) != "ohpwhcfd"` (`403` on missing/wrong key) and verifies the `python3` peer process (`400` otherwise). Passing `data={"auth_key": "ohpwhcfd"}` in `requests.post` sends URL-encoded form data in the `POST` body.
2. **Automated Runner & Cleanup:** `solve.sh` starts `/challenge/server` in a subshell, runs `python3 solve.py | grep -o 'pwn\.college{[^}]*}'` to output only the flag, and terminates the server with `pkill -f /challenge/server`.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

r = requests.post("http://challenge.localhost/trial", data={"auth_key": "ohpwhcfd"})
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
