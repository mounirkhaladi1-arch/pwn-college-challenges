# Challenge Documentation: `http-host-header-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-host-header-curl`
- **Objective:** Send an HTTP `GET` request to `http://challenge.localhost/entry` with a custom `Host: sadservers.com` header via `curl` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Custom `Host` + `/entry` Routing

1. **Custom `Host` Header & `/entry` Endpoint (`curl -sH`):** Passing `-H "Host: sadservers.com"` overrides `curl`'s default `Host` header (`challenge.localhost`) while connecting to `http://challenge.localhost/entry`, returning HTTP `200` with the flag inside the HTML response body.
2. **Regex Flag Extraction & Lifecycle Cleanup:** `grep -o 'pwn\.college{[^}]*}'` extracts the flag token from the `curl` output (catching regex typos like `pwn\.colege` early), while `pkill -f /challenge/server` and subshell startup keep port `80` clean across runs.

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

# Send a silent HTTP GET request to /entry with a custom Host header and extract only the flag
curl -sH "Host: sadservers.com" [http://challenge.localhost/entry](http://challenge.localhost/entry) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
