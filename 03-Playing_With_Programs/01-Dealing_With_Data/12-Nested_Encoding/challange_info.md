# Challenge Documentation: `nested-encoding`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `nested-encoding`
- **Objective:** Generate the 128-character four-layer ASCII hex encoding of `yqwunhqr` via `solve.py` into `payload.txt` and pass `payload.txt` as `sys.argv[1]` to `/challenge/runme` so four `bytes.fromhex(...decode("l1"))` steps recover `b"yqwunhqr"`, without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Quadruple Hex-Encoding Layers

1. **Four Nested Hex Transformations (`8 -> 16 -> 32 -> 64 -> 128` bytes):** Each iteration of `a = a.encode().hex()` encodes the ASCII bytes of the current string as lowercase hex, expanding `yqwunhqr` (`8` bytes) across four rounds into `128` ASCII hex characters without a trailing newline (`end=""`).
2. **File Argument Delivery (`sys.argv[1]`):** `/challenge/runme` reads from `open(sys.argv[1], "rb").read()`, so writing `./solve.py > payload.txt` and passing `/challenge/runme payload.txt` supplies the expected file input.

---

## 💻 Source Implementation (`solve.py`)

```python
#!/usr/bin/env python3

a = "yqwunhqr"
for i in range(0, 4):
    a = a.encode().hex()

print(a, end="")
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Generate 128-byte quadruply hex-encoded payload file without trailing newline
./solve.py > payload.txt

# 2. Pass payload filename as sys.argv[1] to /challenge/runme
/challenge/runme payload.txt
```
