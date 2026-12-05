# Challenge Documentation: `exit`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `exit`
- **Objective:** Write a minimal x86-64 assembly program (`solve.s`) that cleanly terminates the process with exit status `0` via Linux `sys_exit` (`rax = 60`, `rdi = 0`), assemble and link it into `solve`, and pass `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & Linux `sys_exit`

1. **System Call ABI (`sys_exit`, syscall number `60`):** On x86-64 Linux, `syscall` reads the system call number from `rax` (`60` for `sys_exit`) and the first argument (exit status code) from `rdi` (`0` via `xor rdi, rdi`).
2. **Syscall Trace Verification:** `/challenge/run solve` executes the binary and traces syscalls, verifying `execve` followed by `exit(0)` and process exit status `0`.

---

## 💻 Source Implementation (`solve.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Set exit status code to 0 in rdi
    xor rdi, rdi

    # 2. Invoke sys_exit (syscall 60)
    mov rax, 60
    syscall
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble source into object file
as -o solve.o solve.s

# 2. Link object file into standalone executable
ld -o solve solve.o

# 3. Run official challenge runner against executable
/challenge/run solve
```
