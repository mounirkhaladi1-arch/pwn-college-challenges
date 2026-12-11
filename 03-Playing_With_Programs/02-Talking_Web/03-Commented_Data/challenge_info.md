# Challenge Documentation: `commented-data`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `commented-data`
- **Objective:** Inspect `/challenge/server` to identify the `/fulfill` endpoint and `Firefox` `User-Agent` requirement, then inspect the raw HTML response (`view-source:http://challenge.localhost`) to extract the flag hidden inside an HTML comment without logging full flag strings.

---

## 🔬 Low-Level Mechanics & HTML Comment Extraction

1. **Endpoint & `User-Agent` Gate (`GET /fulfill`):** The Flask app restricts access to `GET /fulfill` and verifies `"Firefox"` is present in the `User-Agent` header (`400` otherwise).
2. **Hidden Comment in Response Body (`<!-- ... -->`):** Unlike standard rendered elements, the flag is embedded inside an HTML comment (`<!-- TOP SECRET: <p>...</p> -->`), which browsers do not render on the visual page. Viewing the raw page source (`view-source:http://challenge.localhost` or `Ctrl+U`) reveals the raw HTML response containing the flag.

---

## 💻 Execution & Request Workflow

1. Inspect `/challenge/server` to verify the route and response structure:
   ```bash
   cat /challenge/server
   ```
2. Start the local Flask challenge server:
   ```bash
   /challenge/server
   ```
3. Open `view-source:http://challenge.localhost` in Firefox (or press `Ctrl+U` on `http://challenge.localhost`) to read the HTML comment and retrieve the flag.

<!-- Attach your screenshot below -->

<img width="1621" height="911" alt="image" src="https://github.com/user-attachments/assets/add6291a-03e5-433b-8c5c-8df0f6e7c375" />
