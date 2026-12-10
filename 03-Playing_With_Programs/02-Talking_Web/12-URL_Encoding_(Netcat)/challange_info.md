# Challenge Documentation: `url-encoding-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `url-encoding-netcat`
- **Objective:** Send a raw HTTP/1.1 `GET` request with percent-encoded spaces (`%20`) in the request target (`/progress%20request%20qualify`) and `Host: challenge.localhost` over TCP port `80` via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Percent-Encoded Request Target in `nc`

1. **Percent-Encoding Spaces (`%20`) in HTTP Request Targets:** Spaces are not valid unencoded characters in an HTTP request line (`GET <request-target> HTTP/1.1`). Encoding each space as `%20` (`/progress%20request%20qualify`) and escaping `%` as `%%` inside Bash `printf` transmits literal `%20` sequences over the TCP socket to `nc challenge.localhost 80`.
2. **Peer Process Enforcement (`400` on Python vs. `nc`):** Using a Python client triggers a `400` rejection from the challenge's peer-process/client check, whereas sending the raw HTTP/1.1 request via `nc` satisfies the expected client and returns the flag in the response body.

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

# Send a raw HTTP/1.1 GET request with %20-encoded spaces via nc and extract only the flag
printf "GET /progress%%20request%%20qualify HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
