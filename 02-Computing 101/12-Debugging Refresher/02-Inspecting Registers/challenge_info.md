# Challenge Documentation: `inspecting-registers`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `inspecting-registers`
- **Objective:** Launch `/challenge/embryogdb_level2` in GDB, start execution with `run` (`r`), inspect CPU registers at the `SIGTRAP` breakpoint using `info registers` (or `p/x $r12`), obtain the runtime hex value of `r12`, and resume execution with `continue` (`c`) to submit the value.

---

## 🔬 Low-Level Mechanics & Register Inspection in GDB

1. **Runtime Register State (`info registers`):** After the binary sets a random value in `r12` and hits `SIGTRAP` (`main+339`), `info registers` dumps general-purpose registers (`rax`–`r15`), instruction pointer (`rip`), stack/frame pointers (`rsp`, `rbp`), segment selectors, and `eflags` at that exact execution frame.
2. **Targeted Register Printing (`p/x $r12`):** `print` (`p`) with the `/x` format specifier displays a specific register (such as `$r12`) in hexadecimal, which can then be supplied when prompted after `continue`.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level2

# 2. Disable debuginfod prompt when prompted
n

# 3. Start execution and halt at the SIGTRAP trap
run

# 4. Inspect all registers (or print r12 in hex with `p/x $r12`)
info registers

# 5. Continue execution and enter the hex value of r12 when prompted
continue
```
