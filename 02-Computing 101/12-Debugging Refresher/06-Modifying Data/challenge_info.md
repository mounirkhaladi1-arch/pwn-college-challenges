# Challenge Documentation: `modifying-data`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `modifying-data`
- **Objective:** Automate solving `/challenge/embryogdb_level6` via a GDB script (`solve.gdb`) sourced inside the active GDB session (`source solve.gdb`) so that the stack comparison values match across all loop iterations (`0x3f` / 63 iterations) without manual value entry.

---

## 🔬 Low-Level Mechanics & Memory Modification in GDB

1. **Stack Comparison Frame (`[rbp - 0x10]` vs. `[rbp - 0x18]`):** In `main`, the loop reads user input into `[rbp - 0x10]` (`scanf`), prints `[rbp - 0x10]` and `[rbp - 0x18]`, compares `rdx` (`[rbp - 0x10]`) against `rax` (`[rbp - 0x18]`), and exits with code `1` if unequal before incrementing `[rbp - 0x1c]` (`cmp DWORD PTR [rbp-0x1c], 0x3f; jle ...`).
2. **Automated Memory Overwrite via Breakpoint `commands`:** Setting a breakpoint at the post-read point in `main` with a `silent` `commands` block assigns `*(unsigned long long*)($rbp-0x10) = *(unsigned long long*)($rbp-0x18)` and issues `continue`, automatically satisfying the comparison on every loop pass and calling `win` once the loop completes.

---

## 💻 Session Workflow (`solve.gdb` & `gdb` Commands)

```text
# 1. Example GDB script (solve.gdb)
start
break *main+0x29e
commands
  silent
  set *(unsigned long long*)($rbp-0x10) = *(unsigned long long*)($rbp-0x18)
  continue
end
continue
```

```text
# 2. Launch challenge binary, then source solve.gdb inside GDB
/challenge/embryogdb_level6
source solve.gdb
c
```
