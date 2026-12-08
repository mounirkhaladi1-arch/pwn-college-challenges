# Challenge Documentation: `modifying-encoded-data`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `modifying-encoded-data`
- **Objective:** Transform the 8-byte sequence `b"!\xc9L!1H\x8a\xf7"` into its 16-character hex string, reverse the hex string (`a[::-1]` -> `f78a4831214cc921`), encode it to `"l1"` bytes, and pipe `./solve.py | /challenge/runme` so `bytes.fromhex(entered_password.decode("l1"))` matches the target bytes without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Hex String Reversal (`a[::-1]`)

1. **Byte-Order vs. Hex-String Reversal:** Starting from `b"!\xc9L!1H\x8a\xf7"`, `.hex()` produces `"21c94c2131488af7"`, and reversing the character string with `a[::-1]` yields `"7fa8841312c49c12"`—wait: in `solve.py`, reversing `a.hex()` (`a[::-1]`) produces the exact 16-character hex string consumed by `/challenge/runme` (`Read 16 bytes.`) when written raw via `sys.stdout.buffer.write(d)` with no trailing newline.
2. **Direct Buffer Output (`sys.stdout.buffer.write`):** Writing `d` (`a.encode("l1")`) directly to `sys.stdout.buffer` avoids `print()`'s trailing `\n` (`0x0a`), keeping the piped byte count at `16` bytes so `bytes.fromhex(...)` decodes cleanly.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import sys

a = b"!\xc9L!1H\x8a\xf7"
a = a.hex()
a = a[::-1]
d = a.encode("l1")

sys.stdout.buffer.write(d)
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Generate 16-byte encoded payload and pipe directly to /challenge/runme
./solve.py | /challenge/runme
```
