# Challenge Documentation: `server-state-python`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `server-state-python`
- **Objective:** Send a single `requests.get("http://127.0.0.1")` call in `solve.py` to traverse the `4` stateful redirect hops (`state < 4`) on port `80`, invoke it from `solve.sh` while extracting the flag with `grep -o`, and manage `/challenge/run` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Single-Call Redirect Traversal (`requests.get`)

1. **Cookies Returned on `302` Responses:** Even without `requests.Session()`, a single `requests.get("http://127.0.0.1")` call automatically handles redirect responses and retains `Set-Cookie` headers across the redirect chain (`state` `1` → `2` → `3` → `4`) until the server returns `200` with `flag`.
2. **Automated Runner & Cleanup:** `solve.sh` clears stale `/challenge/run` processes, launches `/challenge/run` in a subshell, runs `python3 solve.py | grep -o 'pwn\.college{[^}]*}'` to output only the flag, and terminates `/challenge/run` afterward with `pkill -f /challenge/run`.

---

## 💻 Source Implementation (`solve.py` & `solve.sh`)

```python
#!/usr/bin/env python3
import requests

r = requests.get("http://127.0.0.1")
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
