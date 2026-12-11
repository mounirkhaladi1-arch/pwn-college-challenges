# Challenge Documentation: `dealing-with-obfuscation`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `dealing-with-obfuscation`
- **Objective:** Replicate the four-stage obfuscation pipeline (`base64.b64encode` -> `encode_to_bits` -> `.hex().encode("l1")` -> `base64.b64encode`) on `b"\xa65\x1f\xfd0\xce\xaf\xf7"` to emit the exact 256-byte Base64 payload and pipe it to `/challenge/runme` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Multi-Stage Obfuscation Pipeline

1. **Four-Stage Byte Expansion (`8` -> `12` -> `96` -> `192` -> `256` Bytes):**
   - `base64.b64encode(b"\xa65\x1f\xfd0\xce\xaf\xf7")` produces the 12-byte Base64 sequence `b"pjUf/TDOr/c="`.
   - `encode_to_bits(...)` iterates over each byte integer `c` in `bytes` (not `str`, where `format(str, "08b")` raises `ValueError`) and formats each as an 8-bit ASCII binary string (`12 * 8 = 96` bytes).
   - `.hex().encode("l1")` hex-encodes those 96 ASCII `'0'`/`'1'` bytes (`0x30` and `0x31`) into 192 ASCII hex bytes (`3031...`).
   - Final `base64.b64encode(...)` encodes the 192 bytes into a 256-byte Base64 stream (`Read 256 bytes.`).
2. **Trailing Newline Sensitivity (`260` vs. `256` Bytes):** `sys.stdin.buffer.read1()` reads the exact byte stream supplied on `stdin`. Omitting `tr -d '\n'` in the shell pipeline introduces a trailing newline byte (`+1` raw byte -> `+4` Base64 chars = `260` bytes), causing equality with `correct_password` (`256` bytes) to fail.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import base64
import sys


def encode_to_bits(s):
    return b"".join(format(c, "08b").encode("latin1") for c in s)


correct_password = b"\xa65\x1f\xfd0\xce\xaf\xf7"
correct_password = base64.b64encode(correct_password)
correct_password = encode_to_bits(correct_password)
correct_password = correct_password.hex().encode("l1")
correct_password = base64.b64encode(correct_password)

sys.stdout.buffer.write(correct_password)
```

---

## 🚀 Execution & Input Workflow

```bash
# Way 1: Python solver writing exact 256-byte obfuscated payload directly to stdout buffer
./solve.py | /challenge/runme

# Way 2: Shell pipeline stripping trailing newline before final base64 encoding
printf "\xa65\x1f\xfd0\xce\xaf\xf7" | base64 -w 0 | xxd -b -c 1 | awk '{printf "%s", $2}' | xxd -p -c 0 | tr -d '\n' | base64 -w 0 | /challenge/runme
```
