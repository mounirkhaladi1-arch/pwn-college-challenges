# Challenge Documentation: `multiple-http-parameters-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `multiple-http-parameters-netcat`
- **Objective:** Send a raw HTTP/1.1 `GET /authenticate` request with multiple `&`-delimited query parameters (`secret_key=wwkjepeu&auth_key=auhopfyj&token=rmpbhuhs`) and `Host: challenge.localhost` over TCP port `80` via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Multi-Parameter Query Strings in `nc`

1. **Ampersand-Separated Query Parameters (`&`):** Flask reads `GET` query parameters via `flask.request.args.get(...)` (`secret_key`, `auth_key`, and `token`). Joining `key=value` pairs with `&` after `?` on `/authenticate` (`/authenticate?secret_key=wwkjepeu&auth_key=auhopfyj&token=rmpbhuhs`) satisfies all three `403` parameter checks in a single request line while passing the `nc` peer-process check (`400` otherwise).
2. **Raw `nc` Framing & Lifecycle Cleanup:** Formatting the request line with `\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n` and piping through `nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'` retrieves the flag, while `pkill -f /challenge/server` and subshell startup keep port `80` clean across runs.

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

# Send a raw HTTP/1.1 GET request with &-separated query parameters via nc and extract only the flag
printf "GET /authenticate?secret_key=wwkjepeu&auth_key=auhopfyj&token=rmpbhuhs HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
