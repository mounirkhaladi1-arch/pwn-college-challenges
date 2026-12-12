# Challenge Documentation: `http-redirects-curl`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-redirects-curl`
- **Objective:** Follow the `302` redirect from `/` to the randomized `/<secret_endpoint>-evaluate` endpoint automatically via `curl -s -L challenge.localhost` inside `solve.sh`, extract the flag with `grep -o`, and manage `/challenge/server` lifecycle cleanly without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Automatic Redirect Following (`curl -L`)

1. **Randomized Endpoint & `302` Redirect (`flask.redirect`):** `/challenge/server` generates a random 8-character `secret_endpoint` at startup, returns `302` from `/` pointing to `/<secret_endpoint>-evaluate`, and requires the `curl` peer process on both routes (`400` otherwise). Passing `-L` (`--location`) instructs `curl` to read the `Location` header and issue the follow-up `GET` request automatically.
2. **Flag Extraction & Lifecycle Cleanup:** Piping `curl -s -L challenge.localhost` into `grep -o 'pwn\.college{[^}]*}'` prints only the flag from the final `200` response, while `pkill -f /challenge/server` and subshell startup keep port `80` clean across runs.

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

# Follow redirects from challenge.localhost via curl -L and extract only the flag
curl -s -L challenge.localhost | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
```
