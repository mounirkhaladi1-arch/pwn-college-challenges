# Challenge Documentation: `http-redirects-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-redirects-python`
- **Objective:** Follow `302` redirects from `http://challenge.localhost` automatically via `requests.get()` in `solve.py`, invoke the script from `solve.sh` while extracting the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Redirect Handling in `requests.get()`

1. **Default Redirect Following (`allow_redirects=True`):** Unlike `curl` (which requires `-L`), Python's `requests.get("http://challenge.localhost")` follows `302` `Location` redirects by default and keeps `python3` as the peer process on both the redirector and randomized target route.
2. **Automated Runner & Cleanup:** `solve.sh` starts `/challenge/server` in a subshell, runs `python3 solve.py | grep -o 'pwn\.college{[^}]*}'` to output only the flag, and terminates the server afterward with `pkill -f /challenge/server`.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

r = requests.get("[http://challenge.localhost](http://challenge.localhost)")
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
