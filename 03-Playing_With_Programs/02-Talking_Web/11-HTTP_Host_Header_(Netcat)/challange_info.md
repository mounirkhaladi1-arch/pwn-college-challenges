# Challenge Documentation: `http-host-header-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-host-header-netcat`
- **Objective:** Send a raw HTTP/1.1 `GET /submit` request carrying a custom `Host: cryptohack.org` header and `Connection: close` over TCP port `80` via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Raw HTTP/1.1 `Host` Framing in `nc`

1. **Explicit `Host` and `Connection: close` Headers (`\r\n` Framing):** Unlike `curl`—which automatically constructs the `Host` header and HTTP/1.1 framing—`nc` sends raw bytes over the socket. Formatting `"GET /submit HTTP/1.1\r\nHost: cryptohack.org\r\nConnection: close\r\n\r\n"` with `printf` provides the request line, custom `Host` value (`cryptohack.org`), clean socket closure after the response, and the terminating blank line (`\r\n\r\n`).
2. **Flag Extraction & Server Cleanup:** Piping `nc challenge.localhost 80` into `grep -o 'pwn\.college{[^}]*}'` isolates the flag from the HTTP response body, while subshell startup and `pkill -f /challenge/server` keep background server processes clean.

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

# pass the path and the host found on cat /challenge/server to nc and extract the flag pwn.college{...} 
printf "GET /submit HTTP/1.1\r\nHost: cryptohack.org\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
