# Challenge Documentation: `http-paths-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-paths-netcat`
- **Objective:** Inspect `/challenge/server` to identify the `/gateway` endpoint and `nc` peer-process enforcement, then transmit a raw HTTP/1.0 `GET /gateway` request via `netcat` (`nc`) over TCP port `80` to extract the flag from the HTML comment without logging full flag strings.

---

## 🔬 Low-Level Mechanics & Peer Process Verification

1. **Socket Peer Process Inspection (`psutil`):** Rather than checking a spoofable `User-Agent` header, the server inspects the underlying TCP socket (`flask.request.input_stream.fileno()`), matches the local/remote socket address pair across system connections, and verifies that the connecting executable is a root-owned `nc` binary (`name_of_program_for(...) in ["nc"]`).
2. **HTTP Request-Target Routing (`GET /gateway HTTP/1.0`):** Because `nc` operates strictly at the TCP transport layer (`nc challenge.localhost 80`), the `/gateway` URL path is specified inside the application-layer HTTP request line (`GET /gateway HTTP/1.0\r\n\r\n`). The response embeds the flag inside an HTML comment (`<!-- TOP SECRET: <p>...</p> -->`), which `grep -o` extracts directly from the raw HTTP body.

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

# Send a raw HTTP/1.0 GET request to /gateway via netcat and extract only the flag
printf "GET /gateway HTTP\(/1.0\r\n\r\\)n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
