# Challenge Documentation: `multiple-form-fields-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `multiple-form-fields-netcat`
- **Objective:** Send a raw HTTP/1.1 `POST /trial` request via `nc` containing four form parameters (`secure_key=vbwurlji&pin=tszszeta&secret=gpqwdmyp&verify=shejreci`) with an exact `Content-Length` (`${#BODY}`, 65 bytes) and `Connection: close` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Exact `Content-Length` for Multi-Field `POST` Bodies

1. **Exact Byte Length (`${#BODY}`):** `"secure_key=vbwurlji&pin=tszszeta&secret=gpqwdmyp&verify=shejreci"` is 65 bytes long (`11+1+8+1+3+1+8+1+6+1+8+1+6+1+8 = 65`). Passing a truncated `Content-Length` (such as `15`) causes Werkzeug/Flask to read only part of the body and return `403` on missing/incomplete form fields.
2. **Dynamic Length Formatting & Lifecycle Cleanup:** Using `${#BODY}` in `printf "...Content-Length: %d...%s" "${#BODY}" "$BODY"` guarantees `Content-Length` always matches the body byte count, while `pkill -f /challenge/server` and subshell startup keep port `80` clean across runs.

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

# Send a raw HTTP/1.1 POST request with multiple form fields and exact Content-Length via nc
BODY="secure_key=vbwurlji&pin=tszszeta&secret=gpqwdmyp&verify=shejreci"
printf "POST /trial HTTP/1.1\r\nHost: challenge.localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" "${#BODY}" "$BODY" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
