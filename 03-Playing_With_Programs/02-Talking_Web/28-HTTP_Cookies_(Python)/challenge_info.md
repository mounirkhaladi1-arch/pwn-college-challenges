# Challenge Documentation: `http-cookies-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-cookies-python`
- **Objective:** Use a `requests.Session()` object in `solve.py` to make an initial `GET` request to `http://127.0.0.1` that stores the returned cookie, follow up with a second `GET` request on the same session to retrieve the flag, run it from `solve.sh` with `grep -o` extraction, and manage `/challenge/run` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Stateful Cookies via `requests.Session()`

1. **Automatic Cookie Persistence Across Requests:** A standalone `requests.get()` does not persist cookies across separate calls, whereas `requests.Session()` stores `Set-Cookie` headers from the first `s.get("http://127.0.0.1")` response in its cookie jar and automatically sends them on the subsequent `s.get("http://127.0.0.1")` request while keeping `python3` as the peer process.
2. **Automated Runner & Cleanup:** `solve.sh` clears stale `/challenge/run` processes, launches `/challenge/run` in a subshell, runs `python3 solve.py | grep -o 'pwn\.college{[^}]*}'` to print only the flag, and terminates the server afterward with `pkill -f /challenge/run`.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

s = requests.Session()
s.get("http://127.0.0.1")
r = s.get("http://127.0.0.1")
print(r.text)
```

```bash
#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/run 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/run >/dev/null 2>&1 &)
sleep 1

# Run the Python request script and extract only the flag
python3 solve.py | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/run 2>/dev/null
```

---

## 🚀 Execution & Request Workflow

```bash
chmod +x solve.py solve.sh
./solve.sh
```
