# Challenge Documentation: `broken-functions`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `broken-functions`
- **Objective:** Inspect `win` in `/challenge/embryogdb_level8` via `disassemble win`, identify the null-pointer dereference at the start of `win`, start the inferior with `run` (`r`), and redirect execution past the fault using `jump *win+35` to open, read, and print the flag.

---

## 🔬 Low-Level Mechanics & Bypassing the Null Dereference via `jump`

1. **Null Pointer Dereference in `win` (`win+12`..`win+33`):** `disassemble win` shows `mov QWORD PTR [rbp-0x8], 0x0` at `<+12>`, followed by loading `[rbp-0x8]` into `rax` (`<+20>`) and dereferencing `DWORD PTR [rax]` (`<+24>`), causing `SIGSEGV` (`Cannot access memory at address 0x0`) when entered from `win+0` (`jump *0x59a1bb556963`).
2. **Jumping Past the Crash (`jump *win+35`):** Jumping directly to `<+35>` (`jump *win+35`) skips the null-pointer dereference and lands right at the `puts@plt` call before `open@plt` (`"/flag"`), `read@plt`, and `write@plt` print the flag.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level8

# 2. Start execution and halt at the SIGTRAP trap in main
run

# 3. Inspect win to locate the instruction after the null dereference
disassemble win

# 4. Jump directly to win+35 to bypass the crash and print the flag
jump *win+35
```
