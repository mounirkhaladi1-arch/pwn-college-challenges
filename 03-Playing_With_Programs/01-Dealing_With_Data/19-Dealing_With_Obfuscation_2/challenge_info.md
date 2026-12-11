# Challenge Documentation: `dealing-with-obfuscation-2`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `dealing-with-obfuscation-2`
- **Objective:** Compute the target `correct_password` bytes from `b"\x91\xb45R)\x1b\x83F"` and invert the transformations applied to `entered_password` (`[::-1]`, `bytes.fromhex(...decode("l1"))`, `[::-1]`, `[::-1]`) to emit the exact 48-byte input via `solve.py` and pipe `./solve.py | /challenge/runme` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Inverting Input Transformations

1. **Evaluating `correct_password` (`8` -> `16` -> `24` Bytes):** Starting with `b"\x91\xb45R)\x1b\x83F"`, two consecutive `[::-1]` reversals cancel out back to the original 8 bytes, `.hex().encode("l1")` produces 16 ASCII hex bytes, and `base64.b64encode(...)` encodes those 16 bytes into a 24-byte Base64 object.
2. **Reversing `entered_password`'s Pipeline (`48` Bytes):**
   - On `entered_password`, the script performs: `entered_password[::-1]`, then `bytes.fromhex(...decode("l1"))`, then two `[::-1]` reversals (which cancel out).
   - To invert `bytes.fromhex(...decode("l1"))` on a `bytes` value, encode its `.hex()` string back to `"l1"` bytes (`target.hex().encode("l1")`), then apply `[::-1]` to undo the initial `entered_password[::-1]` reversal—yielding the exact `48`-byte payload (`Read 48 bytes.`).

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import base64
import sys

# 1. Compute target correct_password bytes
correct_password = b"\x91\xb45R)\x1b\x83F"
correct_password = correct_password[::-1]
correct_password = correct_password[::-1]
correct_password = correct_password.hex().encode("l1")
correct_password = base64.b64encode(correct_password)

# 2. Invert entered_password transformations in reverse order
payload = correct_password.hex().encode("l1")
payload = payload[::-1]

# 3. Write exact 48-byte payload to stdout buffer
sys.stdout.buffer.write(payload)
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Generate 48-byte inverted payload and pipe directly to /challenge/runme
./solve.py | /challenge/runme
```
