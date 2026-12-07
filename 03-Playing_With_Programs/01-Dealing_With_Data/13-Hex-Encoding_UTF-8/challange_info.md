# Challenge Documentation: `hex-encoding-utf-8`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `hex-encoding-utf-8`
- **Objective:** Encode the UTF-8 string `"🐰 🏬 🚝 🔬"` as a 38-character hexadecimal string (`f09f90b020f09f8fac20f09f9a9d20f09f94ac`) without a trailing newline into `payload.txt` via `solve.py`, then pass `payload.txt` as `sys.argv[1]` to `/challenge/runme` so `bytes.fromhex(entered_password.decode("l1"))` recovers the UTF-8 byte sequence without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Multi-Byte UTF-8 Hex Encoding

1. **Multi-Byte UTF-8 + Space Delimiters (`38` Hex Chars / `19` Bytes):** Each emoji (`🐰`, `🏬`, `🚝`, `🔬`) encodes to `4` UTF-8 bytes (`f0 9f 90 b0`, `f0 9f 8f ac`, `f0 9f 9a 9d`, `f0 9f 94 ac`), and each separating space (`' '`) encodes to `1` byte (`20`), totaling `19` UTF-8 bytes or `38` ASCII hex characters (`len == 38`).
2. **Avoiding `bytes` `repr()` Prefixes (`b'...'`):** Printing a `bytes` literal or `repr(bytes)` emits `b'...'` quotes and `\x..` escapes, causing `bytes.fromhex(...)` to fail with `ValueError: non-hexadecimal number found in fromhex() arg at position 1` (`'\''`). Calling `.encode("utf-8").hex()` and printing with `end=""` outputs clean hex digits with no trailing newline.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3

a = "🐰 🏬 🚝 🔬"
a = a.encode("utf-8").hex()

print(a, end="")
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Generate 38-character UTF-8 hex payload file without trailing newline
./solve.py > payload.txt

# 2. Pass payload filename as sys.argv[1] to /challenge/runme
/challenge/runme payload.txt
```
