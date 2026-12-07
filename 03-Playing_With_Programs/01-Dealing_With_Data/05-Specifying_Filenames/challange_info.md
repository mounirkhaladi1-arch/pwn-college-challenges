# Challenge Documentation: `specifying-filenames`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `specifying-filenames`
- **Objective:** Write the exact 8-byte password (`cuoqckbp`) without a trailing newline into `okeu` (`echo -n "cuoqckbp" > okeu`) and pass `okeu` as the first CLI argument (`sys.argv[1]`) to `/challenge/runme` via `solve.sh`, without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Argument-Driven File Input (`sys.argv[1]`)

1. **Dynamic Filename via `sys.argv[1]`:** Instead of hardcoding a filename, `/challenge/runme` opens `sys.argv[1]` in binary read mode (`"rb"`) and reads its raw bytes (`open(sys.argv[1], "rb").read()`).
2. **Newline-Free Payload & CLI Argument Passing:** Writing `cuoqckbp` with `echo -n "cuoqckbp" > okeu` keeps the byte count at `8` with no trailing `\n`, and invoking `/challenge/runme okeu` supplies `"okeu"` as `sys.argv[1]`.

---

## 💻 Source Implementation (`solve.sh`)

```bash
#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into okeu
echo -n "cuoqckbp" > okeu

# 2. Pass filename okeu as sys.argv[1] to /challenge/runme
/challenge/runme okeu
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Make wrapper script executable
chmod +x ./solve.sh

# 2. Execute solve.sh to populate okeu and run /challenge/runme okeu
./solve.sh
```
