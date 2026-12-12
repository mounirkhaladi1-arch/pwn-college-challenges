# Challenge Documentation: `http-forms-without-forms`

## 🛠️ Challenge Overview & Target Track
- **Module:** `talking-web`
- **Challenge Name:** `http-forms-without-forms`
- **Objective:** Inspect `/challenge/server` to identify the `POST /complete` endpoint and required form parameter (`auth_token=stbzrmit`), then craft and transmit a raw browser `POST` request via Firefox Developer Tools (`Network` -> `New Request` / `Edit and Resend`) without an HTML `<form>` element to retrieve the flag without logging full flag strings.

---

## 🔬 Low-Level Mechanics & Browser-Side `POST` Crafting

1. **Method Restriction (`405 Method Not Allowed`):** Navigating directly to `http://challenge.localhost/complete` in Firefox's address bar issues a `GET` request, which Flask rejects with `405` because `/complete` only accepts `POST`.
2. **Manual `POST` Form Submission via Firefox DevTools:** Even when a page renders no HTML `<form>`, attackers can forge arbitrary HTTP methods, headers, and bodies directly from the browser. Using the Firefox `Network` tab's **New Request / Resend** builder to send `POST /complete` with `Content-Type: application/x-www-form-urlencoded` and body `auth_token=stbzrmit` returns `200 OK` (`392 B`), revealing the flag inside the `Response` payload tab.

---

## 💻 Execution & Request Workflow

1. Inspect `/challenge/server` to identify the endpoint, allowed HTTP method, and form credential:
   ```bash
   cat /challenge/server
   ```
2. Start the local Flask challenge server:
   ```bash
   /challenge/server
   ```
3. Open Firefox, press `F12` to open **Developer Tools** -> **Network**, and open the **New Request** panel.
4. Set method to `POST`, URL to `http://challenge.localhost/complete`, add header `Content-Type: application/x-www-form-urlencoded`, enter `auth_token=stbzrmit` in the **Body** field, click **Send**, and read the flag in the **Response** tab.

<!-- Attach your redacted screenshot below -->
<img width="1862" height="840" alt="image" src="https://github.com/user-attachments/assets/cd275802-fa1b-4ee0-9701-7033febb29a0" />
