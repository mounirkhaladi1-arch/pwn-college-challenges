# Challenge Documentation: `http-cookies-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-cookies-netcat`
- **Objective:** Send a raw HTTP/1.1 `GET /` request to `127.0.0.1:80` via `nc` to capture the `Set-Cookie` header value, send a second raw HTTP/1.1 `GET /` request via `nc` including `Cookie: <value>` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/run` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Cookie Capture + Replay in `nc`

1. **Extracting `Set-Cookie` from Raw HTTP Headers:** Requesting `GET / HTTP/1.1` against `127.0.0.1:80` with `Host: 127.0.0.1` and `Connection: close` returns a `Set-Cookie` header (`cookie=<token>; Path=/`). Filtering with `grep -iPo '^Set-Cookie:\s*\K\S+'` and stripping `\r` with `tr -d '\r'` isolates the cookie token into `Cookie` (note: an extra `"$path"` argument to `printf` is simply ignored by the format string).
2. **Sending the `Cookie` Header & Lifecycle Cleanup:** The second `printf` emits `Cookie: %s\r\n` with `"$Cookie"` over `nc 127.0.0.1 80` and pipes through `grep -o 'pwn\.college{[^}]*}'` to print only the flag, while `pkill -f /challenge/run` and subshell startup keep port `80` clean across runs.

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

# Request / via nc, extract Set-Cookie without trailing CR, and replay it in a second GET
Cookie=$(printf "GET / HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n" | nc 127.0.0.1 80 | grep -iPo '^Set-Cookie:\s*\K\S+' | tr -d '\r')
printf "GET / HTTP/1.1\r\nHost: 127.0.0.1\r\nCookie: %s\r\nConnection: close\r\n\r\n" "$Cookie" | nc 127.0.0.1 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/run 2>/dev/null
```
