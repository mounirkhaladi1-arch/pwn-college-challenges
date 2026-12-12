# Challenge Documentation: `http-forms-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-forms-curl`
- **Objective:** Send an HTTP `POST` request carrying form data (`pass=wrxfcbng`) to `http://challenge.localhost/challenge` via `curl -s -d` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Form Data via `POST` (`-d`)

1. **HTTP `POST` Form Body (`flask.request.form`):** `/challenge` accepts `methods=["POST"]` and reads `pass` from `flask.request.form` (`403` on mismatch) while verifying the `curl` peer process (`400` otherwise). Passing `-d "pass=wrxfcbng"` to `curl` sets the method to `POST` with `Content-Type: application/x-www-form-urlencoded` and sends `pass=wrxfcbng` in the request body—even without an HTML `<form>` in the app.
2. **Flag Extraction & Lifecycle Cleanup:** Piping `curl -s -d "pass=wrxfcbng" http://challenge.localhost/challenge` into `grep -o 'pwn\.college{[^}]*}'` isolates the flag, while subshell startup and `pkill -f /challenge/server` keep port `80` clean across runs.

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

# Send a POST request with form parameter pass=wrxfcbng via curl and extract only the flag
curl -s -d "pass=wrxfcbng" [http://challenge.localhost/challenge](http://challenge.localhost/challenge) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
