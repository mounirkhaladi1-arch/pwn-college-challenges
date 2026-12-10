# Challenge Documentation: `reading-flask`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `reading-flask`
- **Objective:** Inspect `/challenge/server` to identify the required endpoint (`/pwn`) and `User-Agent` constraint (`Firefox`), then access `http://challenge.localhost/pwn` via Firefox to retrieve the flag without logging full flag strings.

---

## 🔬 Low-Level Mechanics & Flask Route Validation

1. **Custom Endpoint Routing (`@app.route("/pwn", methods=["GET"])`):** Unlike the root route (`/`), the Flask application only serves the flag on `/pwn` via an HTTP `GET` request.
2. **`User-Agent` Header Inspection:** The server checks `flask.request.headers.get("User-Agent")` and aborts with HTTP `400` unless `"Firefox"` is present in the header string. Navigating directly in Mozilla Firefox satisfies both the path and `User-Agent` checks (`"GET /pwn HTTP/1.1" 200`).

---

## 💻 Execution & Request Workflow

1. Inspect `/challenge/server` to verify the route and header conditions:
   ```bash
   cat /challenge/server
   ```
2. Start the local Flask challenge server:
   ```bash
   /challenge/server
   ```
3. Open Firefox and navigate to `http://challenge.localhost/pwn` to view the flag.

<!-- Attach your screenshot below -->
<img width="1648" height="907" alt="image" src="https://github.com/user-attachments/assets/7d617380-1fb0-45e1-bbd4-bca76803fd91" />
