# Challenge Documentation: `literal-output`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `literal-output`
- **Objective:** Implement a standalone x86-64 program (`print` assembled from `print.s`) that reads a literal format string from `argv[1]` (`[rsp + 16]`), writes each non-null character sequentially to stdout (`fd = 1`) via `sys_write` (`rax = 1`), safely handles missing/empty format strings (`argc < 2` or leading null byte `0x00`), and exits cleanly via `sys_exit` (`rax = 60`, `rdi = 0`).

---

## 🔬 Low-Level Mechanics & Byte-by-Byte Output Loop

1. **Argument Guard (`argc < 2`):** Checks `cmp qword ptr [rsp], 2` with signed `jl .done` so invocations without a format argument jump straight to exit without dereferencing out-of-bounds stack slots.
2. **Null-Terminated String Walk:** Loads `rsi` with `[rsp + 16]` (`argv[1]` pointer), sets `rdi = 1` (`stdout`) and `rdx = 1` (single byte per write), checks `cmp byte ptr [rsi], 0` (`je .done`) on each iteration, issues `sys_write` (`rax = 1`), and advances `rsi` (`inc rsi`).
3. **Clean Termination:** Exits with status `0` (`xor rdi, rdi`, `mov rax, 60`, `syscall`) when reaching the null terminator or when `argc < 2`.

---

## 💻 Source Implementation (`print.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc >= 2 before reading argv[1] at [rsp + 16]
    cmp qword ptr [rsp], 2
    jl .done

    # 2. Load format string pointer and configure stdout single-byte write args
    mov rsi, [rsp + 16]
    mov rdi, 1
    mov rdx, 1

.loop:
    # 3. Stop at null terminator ('\0')
    cmp byte ptr [rsi], 0
    je .done

    # 4. Write current character to stdout and advance pointer
    mov rax, 1
    syscall

    inc rsi
    jmp .loop

.done:
    # 5. Exit cleanly with status 0
    xor rdi, rdi
    mov rax, 60
    syscall
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble source into object file
as -o print.o print.s

# 2. Link object file into standalone executable
ld -o print print.o

# 3. Run official challenge check against executable
/challenge/check print
```
