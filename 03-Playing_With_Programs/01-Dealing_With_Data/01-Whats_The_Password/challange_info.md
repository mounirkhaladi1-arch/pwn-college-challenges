# Challenge Documentation: `whats-the-password`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `whats-the-password`
- **Objective:** Inspect `/challenge/runme` and supply the password (`********`) on `stdin` so `sys.stdin.buffer.read1().strip()` matches `b"********"` and prints the flag.

---

## 🔬 Low-Level Mechanics & Buffered Byte-Stream Input (`read1`)

1. **Reading from `sys.stdin.buffer.read1()`:** `/challenge/runme` reads raw bytes directly from the underlying binary stream of `stdin` using `read1()`, strips surrounding whitespace via `.strip()`, and compares the resulting `bytes` object against `b"********"` (8 bytes).
2. **Supplying Input via `stdin`:** Typing `********` when prompted (or piping `printf '********\n' | /challenge/runme`) delivers the expected bytes to `stdin` rather than passing them as command-line arguments.

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect the challenge script
cat /challenge/runme

# 2. Run /challenge/runme and supply the password on stdin
/challenge/runme
# type the password: ********
```
