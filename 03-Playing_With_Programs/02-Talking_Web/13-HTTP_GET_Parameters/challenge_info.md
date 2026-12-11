# Challenge Documentation: `http-get-parameters`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-get-parameters`
- **Objective:** Send a raw HTTP/1.1 `GET` request with a query string (`/request?signature=bqtooeyp`) and `Host: challenge.localhost` over TCP port `80` via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & HTTP Query Parameters in `nc`

1. **Query String Placement in Request-Target:** HTTP `GET` query parameters (`?signature=bqtooeyp`) are appended directly to the path in the request line (`GET /request?signature=bqtooeyp HTTP/1.1`), paired with `Host: challenge.localhost` (`SERVER_NAME = "challenge.localhost:80"`) and `Connection: close` over raw `nc`.
2. **Lifecycle Cleanup:** Starting `/challenge/server` inside a subshell and running `pkill -f /challenge/server` around the `nc | grep -o` pipeline keeps port `80` clear between runs.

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

# Send a raw HTTP/1.1 GET request with query parameter via nc and extract only the flag
printf "GET /request?signature=bqtooeyp HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
