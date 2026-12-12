# Challenge Documentation: `multiple-form-fields-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `multiple-form-fields-curl`
- **Objective:** Send an HTTP `POST` request with multiple `&`-delimited form fields (`auth_key=wknbddgj&unlock=hoskplkb&hash=abnydllx`) to `challenge.localhost/check` via `curl -s -d` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Multiple Form Fields via `curl -d`

1. **Ampersand-Separated `POST` Form Fields (`-d` vs. `--data-urlencode`):** Passing an `&`-joined string (`auth_key=wknbddgj&unlock=hoskplkb&hash=abnydllx`) to `curl -d` sends a standard `application/x-www-form-urlencoded` `POST` body to `/check` so Flask parses each field individually from `request.form` (unlike `--data-urlencode`, which percent-encodes the entire string as a single value if not passed as separate `name=value` arguments).
2. **Automated Runner & Cleanup:** `solve.sh` clears stale `/challenge/server` instances, starts the server in a subshell, runs `curl -s -d ... | grep -o 'pwn\.college{[^}]*}'` to print only the flag, and terminates the server afterward.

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

# Send a POST request with multiple form fields via curl and extract only the flag
curl -s -d "auth_key=wknbddgj&unlock=hoskplkb&hash=abnydllx" challenge.localhost/check | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
