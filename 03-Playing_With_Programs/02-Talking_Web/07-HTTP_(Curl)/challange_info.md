# Challenge Documentation: `http-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-curl`
- **Objective:** Start `/challenge/server` in the background, send an HTTP `GET` request to `http://challenge.localhost/submission` using `curl`, extract the flag from the HTML response with `grep -o`, and clean up the server process via `solve.sh` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Automated `curl` Request Lifecycle

1. **HTTP `GET /submission` via `curl`:** `curl -s http://challenge.localhost/submission` issues a silent HTTP request to the `/submission` route on port `80` and prints the returned HTML document containing the flag inside a `<p>` tag, which `grep -o 'pwn\.college{[^}]*}'` filters directly from `stdout`.
2. **Subshell Lifecycle & Process Cleanup:** Launching `(/challenge/server >/dev/null 2>&1 &)` inside a subshell suppresses job-termination noise in the parent shell, while `pkill -f /challenge/server` before and after the request prevents port-`80` conflicts and leaves no lingering background server process.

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
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Send a silent HTTP GET request to /submission via curl and extract only the flag
curl -s [http://challenge.localhost/submission](http://challenge.localhost/submission) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
