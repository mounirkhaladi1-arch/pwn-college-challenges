# Challenge Documentation: `decoding-base64`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `decoding-base64`
- **Objective:** Decode the Base64 password string `b"XH16gGsHceo="` into 8 raw binary bytes via `base64.b64decode(correct_password.decode("l1"))` in `solve.py`, write them to `sys.stdout.buffer`, and pipe `./solve.py | /challenge/runme` so `entered_password == correct_password` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Base64 Decoding (`base64.b64decode`)

1. **Base64 Decoding vs. Re-Encoding:** Piping `echo -n "XH16gGsHceo=" | base64` encodes the Base64 string a second time (`WEgxNmdHc0hjZW89`), whereas `/challenge/runme` calls `base64.b64decode(correct_password.decode("l1"))` to decode `XH16gGsHceo=` into the 8 underlying binary bytes (`Read 8 bytes.`).
2. **Direct Raw Byte Output:** Reading via `sys.stdin.buffer.read1()` expects exact raw bytes rather than ASCII text or trailing newlines. Writing the decoded `bytes` object directly with `sys.stdout.buffer.write(a)` sends the exact 8 bytes required for equality.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import base64
import sys

correct_password = b"XH16gGsHceo="
decoded_password = base64.b64decode(correct_password.decode("l1"))

sys.stdout.buffer.write(decoded_password)
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Decode Base64 password into raw bytes and pipe directly to /challenge/runme
./solve.py | /challenge/runme
```
