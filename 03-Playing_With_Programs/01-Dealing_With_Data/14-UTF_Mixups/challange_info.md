# Challenge Documentation: `utf-mixups`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `utf-mixups`
- **Objective:** Encode `"bseddhtm"` into UTF-16 bytes (`18` bytes including the byte-order mark) via `solve.py` (`sys.stdout.buffer.write(a.encode("utf-16"))`), write the output to a file (`./solve.py > payload.txt`), and pass that file path as `sys.argv[1]` to `/challenge/runme` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & UTF-16 Encoding (`18` Bytes w/ BOM)

1. **UTF-16 Byte Length (`8` Chars -> `18` Bytes):** Encoding the 8 ASCII characters of `"bseddhtm"` with `.encode("utf-16")` prepends a 2-byte UTF-16 BOM (`0xff 0xfe` on little-endian) followed by 2 bytes per character (`8 * 2 = 16` bytes), totaling `18` bytes (`Read 18 bytes.`).
2. **String `.encode()` vs. Bytes `.decode()`:** Calling `.decode("l1")` on a Python `str` (`"bseddhtm"`) raises `AttributeError: 'str' object has no attribute 'decode'` because `str` objects encode to `bytes` via `.encode("utf-16")`, while `bytes` objects decode to `str`. Writing `c` directly to `sys.stdout.buffer.write(c)` avoids `print()` formatting or trailing newlines.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3
import sys

a = "bseddhtm"
c = a.encode("utf-16")

sys.stdout.buffer.write(c)
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Generate 18-byte UTF-16 payload file
./solve.py > payload.txt

# 2. Pass payload filename as sys.argv[1] to /challenge/runme
/challenge/runme payload.txt
```
