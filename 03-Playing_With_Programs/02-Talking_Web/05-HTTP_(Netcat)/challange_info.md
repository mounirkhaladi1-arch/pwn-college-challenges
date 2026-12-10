# Challenge Documentation: `http-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-netcat`
- **Objective:** Craft and transmit a raw plaintext HTTP/1.0 `GET /` request over TCP port `80` using `netcat` (`nc`) to `challenge.localhost` and parse the `X-Flag` response header without logging full flag strings.

---

## 🔬 Low-Level Mechanics & Raw HTTP Framing over TCP

1. **Raw HTTP/1.0 Request Line & CRLF Termination:** Unlike browsers or `curl`, `nc` opens a raw TCP socket without automatically adding HTTP framing or headers. Sending `"GET / HTTP/1.0\r\n\r\n"` provides a valid HTTP/1.0 request line followed by the mandatory blank CRLF line (`\r\n\r\n`) signaling the end of headers (and omitting the `Host:` header required in HTTP/1.1).
2. **Subshell Process Lifecycle & Header Extraction:** Spawning `/challenge/server` inside a subshell (`(/challenge/server >/dev/null 2>&1 &)`) binds port `80` cleanly without triggering Bash job-control termination notices, allowing `nc` to read the response and extract the `X-Flag` header before `pkill` cleans up the server.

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

# Send a raw HTTP/1.0 GET request via netcat and extract only the flag
printf "GET / HTTP\(/1.0\r\n\r\\)n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
