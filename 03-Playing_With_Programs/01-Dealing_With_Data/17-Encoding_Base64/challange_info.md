# Challenge Documentation: `encoding-base64`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `encoding-base64`
- **Objective:** Encode the 8 raw bytes (`b"\x03\xf7V\xbfm\xa3\x1a\xb2"`) into the 12-character Base64 string (`A/dWv22jGrI=`) and supply it to `/challenge/runme` (which decodes user input with `base64.b64decode`) via either Python (`./solve.py | /challenge/runme`) or Bash (`echo -ne "\x03\xf7V\xbfm\xa3\x1a\xb2" | base64 | /challenge/runme`), without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Base64 Encoding (`8` Bytes -> `12` Chars)

1. **Encoding Raw Bytes to Base64 (`A/dWv22jGrI=`):** `/challenge/runme` reads input from `stdin` and runs `base64.b64decode(entered_password.decode("l1"))` against the 8 target bytes (`\x03\xf7\x56\xbf\x6d\xa3\x1a\xb2`). Encoding those 8 bytes (`64` bits) produces `ceil(64 / 6) * 4 = 12` Base64 ASCII bytes (`A/dWv22jGrI=`).
2. **Piping Output vs. Piping Commands & `read1()` Behavior:** Passing the literal command string (`echo ./solve.py | /challenge/runme`) feeds text rather than the Base64 payload, while running `/challenge/runme` interactively or piping from `base64` appends a trailing `\n` (`13` bytes read), which `base64.b64decode()` ignores when decoding valid Base64 characters. Writing directly via `sys.stdout.buffer.write(a)` in `solve.py` sends the exact `12` Base64 bytes (`Read 12 bytes.`).

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import base64
import sys

correct_password = b"\x03\xf7V\xbfm\xa3\x1a\xb2"
encoded_password = base64.b64encode(correct_password)

sys.stdout.buffer.write(encoded_password)
```

---

## 🚀 Execution & Input Workflow (Python & Bash)

```bash
# Way 1: Python script writing exact 12 Base64 bytes without trailing newline
./solve.py | /challenge/runme

# Way 2: Bash raw byte stream encoded via standard base64 utility
echo -ne "\x03\xf7V\xbfm\xa3\x1a\xb2" | base64 | /challenge/runme
```
