# Challenge Documentation: `modifying-encoded-data`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `modifying-encoded-data`
- **Objective:** Produce the exact 16-character hex string (`f78a4831214cc921`, no `0x` prefix and no trailing newline) via `solve.py` and pipe it to `/challenge/runme` (`./solve.py | /challenge/runme`) so `bytes.fromhex(entered_password.decode("l1"))` matches the expected decoded bytes without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Hex Payload Precision

1. **Exact 16-Byte Hex Stream (`Read 16 bytes.`):** `/challenge/runme` reads raw bytes from `stdin`, decodes them with `"l1"` (`latin-1`), and passes the result to `bytes.fromhex(...)`. Adding a trailing newline (`17` bytes) alters the raw input length, while prepending `0x` (`19` bytes) causes `bytes.fromhex()` to fail on `'x'`.
2. **Avoiding Unintended File Arguments & Escape Sequences:** Passing a non-existent or non-hex file as `sys.argv[1]` (such as `./solve.py > eovv` followed by `/challenge/runme eovv` when `eovv` contains terminal escape bytes like `^[[A` instead of the hex payload) causes `ValueError` inside `bytes.fromhex()`. Piping `./solve.py | /challenge/runme` delivers the clean 16-character hex payload directly to `stdin`.

---

## 💻 Execution & Input Workflow

```bash
# 1. Generate 16-character hex output without trailing newline and pipe to /challenge/runme
./solve.py | /challenge/runme
```
