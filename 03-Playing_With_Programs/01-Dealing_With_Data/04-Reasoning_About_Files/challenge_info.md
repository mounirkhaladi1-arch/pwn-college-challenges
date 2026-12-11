# Challenge Documentation: `reasoning-about-files`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `reasoning-about-files`
- **Objective:** Create the binary file `okeu` with the exact 8-byte password (`mmbeqcvt`) and no trailing newline (`echo -n "mmbeqcvt" > okeu`), run `./solve.sh`, and satisfy `open("okeu", "rb").read() == b"mmbeqcvt"` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & File-Backed Byte Validation

1. **Binary File Input (`open("okeu", "rb").read()`):** The challenge reads raw bytes directly from `./okeu` rather than `stdin` or CLI arguments, rejecting missing files (`FileNotFoundError`) and warning if `b"\n"` is present.
2. **Exact 8-Byte File Write (`echo -n`):** Writing via `echo -n "mmbeqcvt" > okeu` stores the exact 8 bytes (`mmbeqcvt`) without a trailing newline (`0x0a`), matching `correct_password` (`len == 8`).

---

## 💻 Source Implementation (`solve.sh`)

```bash
#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into okeu
echo -n "mmbeqcvt" > okeu

# 2. Run the challenge check
cat okeu | /challenge/runme
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Write exact 8-byte payload into okeu and make solve.sh executable
echo -n "mmbeqcvt" > okeu
chmod +x ./solve.sh

# 2. Execute solve.sh
./solve.sh
```
