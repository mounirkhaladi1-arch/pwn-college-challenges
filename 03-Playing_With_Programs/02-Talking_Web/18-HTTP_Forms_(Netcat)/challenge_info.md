# Challenge Documentation: `http-forms-netcat`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-forms-netcat`
- **Objective:** Send a raw HTTP/1.1 `POST /task` request with `Host: challenge.localhost`, `Content-Type: application/x-www-form-urlencoded`, `Content-Length: 15`, and body `secret=qodvhyrg` over TCP port `80` via `nc` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Raw `POST` Body Framing in `nc`

1. **Header vs. Body Separation (`\r\n\r\n`) & `Content-Length` (`15` Bytes):** `flask.request.form.get("secret", None)` only parses URL-encoded form fields from the HTTP body after a blank line (`\r\n\r\n`) when `Content-Type` is `application/x-www-form-urlencoded` (a leading `/` in `/application/x-www-form-urlencoded` or placing `secret=qodvhyrg` in the header section causes `403` mismatches). The payload `secret=qodvhyrg` is `15` bytes (`len("secret=qodvhyrg") == 15`), matching `Content-Length: 15`.
2. **Peer Process Verification (`nc`) & Port `80` Bind Conflicts:** `/challenge/server` requires `name_of_program_for(peer_process_of(...))` to be `"nc"` (`400` otherwise) and fails with `Address already in use` if a prior instance is still bound to port `80`. `solve.sh` clears stale processes with `pkill -f /challenge/server`, starts the server in a subshell, sends the raw `POST` payload through `nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'`, and cleans up afterward.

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

# Send a raw HTTP/1.1 POST request with form body via nc and extract only the flag
printf "POST /task HTTP/1.1\r\nHost: challenge.localhost\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: 15\r\nConnection: close\r\n\r\nsecret=qodvhyrg" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
