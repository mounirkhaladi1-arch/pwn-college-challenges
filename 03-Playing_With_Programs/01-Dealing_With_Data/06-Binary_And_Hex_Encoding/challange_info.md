# Challenge Documentation: `binary-and-hex-encoding`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `binary-and-hex-encoding`
- **Objective:** Supply the exact 2-byte password (`f0`) without a trailing newline to `/challenge/runme` via `stdin` (`echo -n "f0" | /challenge/runme`) without creating a wrapper script (`solve.sh`) or embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Exact Byte-Stream Input (`echo -n`)

1. **Two-Byte Input Without Trailing Newline:** Piping `echo -n "f0" | /challenge/runme` sends the exact 2 ASCII bytes (`0x66`, `0x30`) without a trailing `\n` (`0x0a`), matching the 2-byte expected input (`Read 2 bytes.`).
2. **Direct One-Liner Execution:** Because the payload fits cleanly in a single `echo -n` pipeline without file setup, running `echo -n "f0" | /challenge/runme` directly satisfies the challenge without needing `solve.sh`.

---

## 💻 Execution & Input Workflow

```bash
# Supply exact 2-byte password without trailing newline to /challenge/runme
echo -n "f0" | /challenge/runme
```
