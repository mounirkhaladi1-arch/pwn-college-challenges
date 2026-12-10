# Challenge Documentation: `http-metadata`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-metadata`
- **Objective:** Inspect `/challenge/server` to identify the `/submission` endpoint and `Firefox` `User-Agent` gate, then inspect the HTTP response headers via Firefox Developer Tools (`Network` tab) to extract the flag stored inside the custom `X-Flag` response header without logging full flag strings.

---

## 🔬 Low-Level Mechanics & Custom HTTP Response Headers

1. **Endpoint & `User-Agent` Validation (`GET /submission`):** The Flask server restricts access to `GET /submission` and aborts with HTTP `400` unless `"Firefox"` appears in the `User-Agent` header.
2. **Metadata Delivery via `X-Flag` Response Header:** Instead of rendering the flag in the HTML response body (`<html>...<h1>Great job!</h1>...</html>`), the server attaches it as HTTP metadata via `response.headers["X-Flag"]`. Opening Firefox Developer Tools (`F12` / `Ctrl+Shift+I`), selecting the `Network` tab, clicking the `200 GET /submission` request, and inspecting the `Response Headers` pane reveals the `X-Flag` value.

---

## 💻 Execution & Request Workflow

1. Inspect `/challenge/server` to confirm the target route and response header key:
   ```bash
   cat /challenge/server
   ```
2. Start the local Flask challenge server:
   ```bash
   /challenge/server
   ```
3. Open Firefox, open Developer Tools (`Network` tab), and navigate to `http://challenge.localhost` (refreshing if needed to capture the request).
4. Select the `GET /submission` (`200`) entry and scroll down in the `Headers` -> `Response Headers` panel to read `X-Flag`.

<!-- Attach your screenshot below -->
<img width="1876" height="968" alt="image" src="https://github.com/user-attachments/assets/e5436b98-65a0-4740-ab2e-6a94e021c096" />
