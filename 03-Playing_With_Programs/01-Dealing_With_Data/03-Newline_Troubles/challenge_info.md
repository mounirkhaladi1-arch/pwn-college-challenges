# Challenge Documentation: `newline-troubles`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `newline-troubles`
- **Objective:** Write the exact 8-byte payload (`gszudhjc`) without a trailing newline (`echo -n "gszudhjc" > solve.s`, `wc -c solve.s` -> `8`), run it via an executable wrapper script (`solve.sh`, `chmod +x ./solve.sh`), and pipe `solve.s` into `/challenge/runme` (`cat solve.s | /challenge/runme`) without embedding full flag strings in repository documentation.

---

## 🔬 Low-Level Mechanics & Trailing Newline Byte Count (`echo` vs. `echo -n`)

1. **Trailing Newline Overhead (`9` vs. `8` bytes):** `echo "gszudhjc" > solve.s` appends a trailing `\n` (`0x0a`), producing `9 solve.s` (`wc -c`). Using `echo -n "gszudhjc" > solve.s` omits the trailing newline so `wc -c solve.s` reports the exact `8` bytes (`gszudhjc`).
2. **Executable Wrapper Script (`solve.sh`):** Marking `solve.sh` executable (`chmod +x ./solve.sh`, passing mode before target path) automates generating `solve.s` with `echo -n` and piping its contents into `/challenge/runme` (`cat solve.s | /challenge/runme`) without leaving full flag values in logs.

---

## 💻 Source Implementation (`solve.sh`)

```bash
#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into solve.s
echo -n "gszudhjc" > solve.s

# 2. Pipe solve.s bytes into /challenge/runme
cat solve.s | /challenge/runme
```

---

## 🚀 Execution & Input Workflow

```bash
# 1. Make wrapper script executable (mode before file path)
chmod +x ./solve.sh

# 2. Execute wrapper script to generate 8-byte solve.s and run /challenge/runme
./solve.sh
```
