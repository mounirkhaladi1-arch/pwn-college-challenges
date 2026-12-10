# Challenge Documentation: `multiple-http-parameters-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `multiple-http-parameters-curl`
- **Objective:** Send an HTTP `GET` request to `http://challenge.localhost/evaluate` with multiple URL-encoded query parameters (`verify=kxqhhioe`, `auth_pass=azymkygt`, `secret=bqgqpqox`) via `curl -s -G --data-urlencode` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & URL-Encoded Query Parameters via `curl -G`

1. **Appending Encoded Parameters to a `GET` URL (`-G --data-urlencode`):** By default, `--data-urlencode` makes `curl` send a `POST` request; pairing it with `-G` (`--get`) forces `curl` to percent-encode each `key=value` argument and append them to the target URL (`/evaluate?verify=kxqhhioe&auth_pass=azymkygt&secret=bqgqpqox`) on a `GET` request while `-s` keeps output silent.
2. **Flag Extraction & Lifecycle Cleanup:** Piping `curl -s -G --data-urlencode ...` into `grep -o 'pwn\.college{[^}]*}'` isolates the flag token from the HTML body, while subshell startup and `pkill -f /challenge/server` keep port `80` clean across runs.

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

# Send a GET request to /evaluate with URL-encoded query parameters via curl and extract only the flag
curl -s -G --data-urlencode "verify=kxqhhioe" --data-urlencode "auth_pass=azymkygt" --data-urlencode "secret=bqgqpqox" [http://challenge.localhost/evaluate](http://challenge.localhost/evaluate) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
