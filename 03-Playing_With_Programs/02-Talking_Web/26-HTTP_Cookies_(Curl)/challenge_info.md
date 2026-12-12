# Challenge Documentation: `http-cookies-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-cookies-curl`
- **Objective:** Start `/challenge/run` (listening on `http://127.0.0.1:80`), extract the `cookie=...` token from `curl -s -i http://127.0.0.1`, replay it with `curl -s -b "$cookie" http://127.0.0.1` inside `solve.sh`, extract the flag with `grep -oP`, and clean up `/challenge/run` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & `/challenge/run` Cookie Flow

1. **Server Binary & Host Difference (`/challenge/run` on `127.0.0.1`):** Unlike earlier challenges using `/challenge/server` on `challenge.localhost`, this challenge runs `/challenge/run` on `http://127.0.0.1:80` and returns a `302` redirect with `Set-Cookie: cookie=<token>; Path=/` on the first request.
2. **Extracting & Replaying the Cookie in `solve.sh`:** Capturing `cookie=$(curl -s -i http://127.0.0.1 | grep -oP 'cookie=[^;]+' | head -n1)` and passing `-b "$cookie"` to `curl -s -b "$cookie" http://127.0.0.1 | grep -oP 'pwn\.college\{[^}]+\}'` retrieves the flag in one run while `pkill -f /challenge/run` cleans up the server process.

---

## 💻 Execution & Request Workflow

```bash
chmod +x solve.sh
./solve.sh
```

### Script (`solve.sh`)

```bash
#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/run 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/run >/dev/null 2>&1 &)
sleep 1

# Fetch Set-Cookie from the initial response, replay it with curl -b, and extract only the flag
cookie=$(curl -s -i http://127.0.0.1 | grep -oP 'cookie=[^;]+' | head -n1)
curl -s -b "$cookie" http://127.0.0.1 | grep -oP 'pwn\.college\{[^}]+\}'

# Terminate the background server cleanly
pkill -f /challenge/run 2>/dev/null
```
