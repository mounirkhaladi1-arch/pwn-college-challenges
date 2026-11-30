# Challenge Documentation: `newline-escapes`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `newline-escapes`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`) so that scanning `argv[1]` (`[rsp + 16]`) translates the two-byte escape sequence `\n` (`0x5c` followed by `'n'`) into a single ASCII newline byte (`0x0a`, LF) written to stdout (`fd = 1`), while writing ordinary characters byte-by-byte and exiting cleanly with status `0`.

---

## 🔬 Low-Level Mechanics & Escape Sequence Translation

1. **Escape Detection (`0x5c` + `'n'`):** During the string scan loop (`rsi` pointing into `argv[1]`), if `byte ptr [rsi]` equals `0x5c` (`'\'`), execution branches to `.backslash` and checks `byte ptr [rsi + 1]` for `'n'`. If the next byte is not `'n'`, control returns to `.loop` to print the literal byte normally.
2. **Stack-Backed Single-Byte Write (`0x0a`):** When `\n` is matched, `rsi` (the current read cursor) is saved on the stack (`push rsi`), `0x0a` (`'\n'`) is pushed onto the stack (`push 0x0a`), and `rsi` is temporarily pointed to `rsp` (`mov rsi, rsp`) so `sys_write` (`rax = 1`, `rdi = 1`, `rdx = 1`) emits a single newline byte.
3. **Stack Cleanup & Pointer Advance:** After the syscall, the temporary byte is popped (`pop rax`), the original format string pointer is restored (`pop rsi`), and `rsi` advances by `2` (`add rsi, 2`) to step past both `\` and `n`.

---

## 💻 Source Implementation (`print.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc >= 2 before reading argv[1] at [rsp + 16]
    cmp qword ptr [rsp], 2
    jl .done

    # 2. Initialize format string pointer (rsi) and stdout 1-byte write args
    mov rsi, [rsp + 16]
    mov rdi, 1
    mov rdx, 1

.loop:
    # 3. Detect backslash ('\') escape prefix (0x5c)
    cmp byte ptr [rsi], 0x5c
    je .backslash

    # 4. Stop at null terminator ('\0')
    cmp byte ptr [rsi], 0
    je .done

    # 5. Write ordinary byte to stdout and advance pointer by 1
    mov rax, 1
    syscall

    inc rsi
    jmp .loop

.backslash:
    # 6. Check if the following byte is 'n'; otherwise print literal byte
    cmp byte ptr [rsi + 1], 'n'
    jne .loop

    # 7. Emit a single newline byte (0x0a) from the stack
    mov rax, 1
    push rsi
    push 0x0a
    mov rsi, rsp
    syscall
    pop rax
    pop rsi

    # 8. Skip both '\' and 'n' input bytes
    add rsi, 2
    jmp .loop

.done:
    # 9. Exit cleanly with status 0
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
