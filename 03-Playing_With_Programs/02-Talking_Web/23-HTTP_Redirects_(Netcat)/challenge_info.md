# Challenge Documentation: `http-redirects-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-redirects-netcat`
- **Objective:** Send a raw HTTP/1.1 `GET /` request via `nc` to read the redirect target from the `Location` header, follow that path with a second raw HTTP/1.1 `GET` request via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Following `Location` Redirects in `nc`

1. **Extracting the Redirect Target (`Location` Header):** Raw `nc` does not automatically follow `3xx` redirects. Issuing `GET / HTTP/1.1` with `Host: challenge.localhost` and `Connection: close`, filtering `grep -iPo '^Location:\s*\K\S+'`, and stripping trailing `\r` via `tr -d '\r'` captures the redirect path cleanly into `$path`.
2. **Second `GET` Request & Lifecycle Cleanup:** Sending `GET %s HTTP/1.1` for `"$path"` via `nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'` completes the redirect chain in a single automated run, while `pkill -f /challenge/server` and subshell startup keep port `80` clean across executions.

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

# Request / via nc, parse the Location header target without trailing CR, and follow it
path=$(printf "GET / HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -iPo '^Location:\s*\K\S+' | tr -d '\r')
printf "GET %s HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" "$path" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
