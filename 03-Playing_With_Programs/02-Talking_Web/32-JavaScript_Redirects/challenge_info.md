# Challenge Documentation: `javascript-redirects`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `javascript-redirects`
- **Objective:** Implement a standalone Python solver script (`solve.py`) that writes `/home/hacker/public_html/solve.html` redirecting `window.location` to `http://challenge.localhost/authenticate`, starts `/challenge/server` on `challenge.localhost:80`, runs `/challenge/client` so the root-owned headless Firefox browser visits `http://challenge.localhost:80/~hacker/solve.html` and executes the redirect to `/authenticate`, extracts the flag via regex, and cleans up `/challenge/server` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Client-Side JavaScript Redirect to `/authenticate`

1. **Public HTML Hosting & Root-Owned Browser Check:** `/challenge/server` serves `/home/hacker/public_html/<path>` under `/~hacker/<path:path>` and requires `peer_process_of(...).username() == "root"` on `/authenticate` (`400` otherwise). `/challenge/client` listens on port `80` and launches a root-owned headless Firefox WebDriver session that visits `http://challenge.localhost:80/~hacker/solve.html`.
2. **JavaScript `window.location` Redirect & Process Cleanup:** When Firefox loads `/home/hacker/public_html/solve.html`, `<script>window.location = "http://challenge.localhost/authenticate";</script>` navigates the root-owned browser to `/authenticate`, returning the flag in the rendered HTML. `solve.py` spawns `/challenge/server`, runs `/challenge/client`, matches the flag pattern cleanly, and terminates `/challenge/server` in a `finally` block.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import os
import re
import subprocess
import time


def main() -> None:
    os.makedirs("/home/hacker/public_html", exist_ok=True)
    with open("/home/hacker/public_html/solve.html", "w", encoding="utf-8") as f:
        f.write('<script>\n  window.location = "http://challenge.localhost/authenticate";\n</script>\n')

    server_proc = subprocess.Popen(
        ["/challenge/server"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    try:
        time.sleep(0.5)
        res = subprocess.run(["/challenge/client"], capture_output=True, text=True, check=True)
        match = re.search(r"pwn\.college\{[^}]+\}", res.stdout)
        if match:
            print(match.group(0))
    finally:
        server_proc.terminate()
        server_proc.wait()


if __name__ == "__main__":
    main()
```

---

## 🚀 Execution & Request Workflow

```bash
chmod +x solve.py
python3 solve.py
```
