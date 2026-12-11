# Challenge Documentation: `more-hex`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `more-hex`
- **Objective:** Provide the 8-byte hex string (`8adbccdeeb9db19a`, no `0x` prefix) via `stdin` to `/challenge/runme` so `bytes.fromhex(entered_password.decode("l1"))` decodes to `b"\x8a\xdb\xcc\xde\xeb\x9d\xb1\x9a"` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & `bytes.fromhex()` Decoding

1. **Rejecting the `0x` Prefix:** `bytes.fromhex()` expects raw hexadecimal pairs (`0-9`, `a-f`, `A-F`) and ignores whitespace, whereas a leading `0x` causes `ValueError: non-hexadecimal number found in fromhex() arg at position 1` (`'x'` at index `1`).
2. **Decoding Hex to Raw Bytes (`l1` / `latin-1`):** `/challenge/runme` reads raw bytes via `sys.stdin.buffer.read1()`, decodes them with `"l1"` (`latin-1`), and passes the string to `bytes.fromhex(...)`, producing the 8 target bytes (`8a db cc de eb 9d b1 9a`).

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect challenge script
cat /challenge/runme

# 2. Supply raw hex string (without 0x prefix) on stdin
echo -n "8adbccdeeb9db19a" | /challenge/runme
