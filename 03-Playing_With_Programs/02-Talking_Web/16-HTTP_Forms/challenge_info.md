# HTTP Forms

## Challenge Overview
* **Host**: `http://challenge.localhost:80`
* **Endpoint**: `/check` (`POST`)
* **Requirements**:
  * `Host` header must match `challenge.localhost:80` (or `challenge.localhost` on port 80).
  * `User-Agent` header must contain `Firefox`.
  * Form parameter `login_key` must equal `qclffozo`.

## Server Analysis
The Flask server defines two routes:
1. `GET /`: Serves an HTML form submitting a `POST` request to `/check` with an input field named `login_key`.
2. `POST /check`: Validates two conditions before returning `/flag`:
   * Checks that `"Firefox"` is present in the `User-Agent` header (`400 Bad Request` otherwise).
   * Checks that `flask.request.form.get("login_key")` equals `"qclffozo"` (`403 Forbidden` otherwise).

## Solution
1. Start the server in the terminal:
   ```bash
   /challenge/server
   ```
2. Open **Mozilla Firefox** (which automatically sends `"Firefox"` in its `User-Agent` header) and navigate to `http://challenge.localhost`.
3. Enter `qclffozo` into the `login_key` input field and click **Submit** to send the `POST` request to `/check` and retrieve the flag.
<img width="1904" height="919" alt="image" src="https://github.com/user-attachments/assets/ede4d937-5d35-4874-a854-47d34ef1dad6" />
