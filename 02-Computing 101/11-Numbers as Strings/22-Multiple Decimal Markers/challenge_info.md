# Challenge Documentation: `multiple-decimal-markers`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `multiple-decimal-markers`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`, linked with `atoi.o` and `itoa.o`) so scanning `argv[1]` (`[rsp + 16]`) consumes sequential command-line arguments (`argv[2]`, `argv[3]`, ...) in order across multiple `%d` markers (`0x25` followed by `'d'`), parsing each via `atoi`, formatting via `itoa` into a 32-byte stack buffer, writing to stdout (`fd = 1`), and preserving `\n`, `\\`, `%%`, literal characters, and clean exit (`sys_exit` status `0`).

---

## 🔬 Low-Level Mechanics & Sequential Argument Cursor

1. **Callee-Saved `argv` Offset Cursor (`r13`):** Initializes `r13 = 24` (byte offset of `argv[2]` relative to `rsp` at entry). Because `r13` is callee-saved under the System V AMD64 ABI, its value survives across `atoi`, `itoa`, and `syscall`.
2. **Sequential Consumption & Advance:** On each `%d` match, `.percent_d` saves the format cursor `rsi` in `r12`, loads `[rsp + r13]` into `rbx` and dereferences `[rbx]` into `rdi` for `atoi`, and adds `8` to `r13` (`add r13, 8`) so the next `%d` reads the subsequent `argv` pointer (`argv[3]`, `argv[4]`, ...).
3. **Stack Buffer Formatting & Loop Continuation:** Formats the parsed integer via `itoa` into a 32-byte scratch buffer (`sub rsp, 32`), writes `rax` bytes to `fd = 1` via `sys_write` (`rax = 1`), reclaims the 32 bytes (`add rsp, 32`), restores `rsi` from `r12` and `rdx` to `1`, and advances `rsi` by `2` (`add rsi, 2`) to continue scanning the format string.

---

## 💻 Source Implementation (`print.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc >= 2 before reading argv[1] at [rsp + 16]
    cmp qword ptr [rsp], 2
    jl .done

    # 2. Initialize format cursor (rsi), next argv offset r13 = 24 (argv[2]), and write args
    mov rsi, [rsp + 16]
    mov r13, 24
    mov rdi, 1
    mov rdx, 1

.loop:
    # 3. Dispatch on backslash ('\'), percent ('%'), or null terminator ('\0')
    cmp byte ptr [rsi], 0x5c
    je .backslash

    cmp byte ptr [rsi], 0x25
    je .percent

    cmp byte ptr [rsi], 0
    je .done

    # 4. Write ordinary byte to stdout and advance cursor by 1
    mov rax, 1
    syscall

    inc rsi
    jmp .loop

.done:
    # 5. Exit cleanly with status 0
    xor rdi, rdi
    mov rax, 60
    syscall

.backslash:
    # 6. Check for '\n' escape or '\\' doubled backslash
    cmp byte ptr [rsi + 1], 'n'
    je .backslash_n

    cmp byte ptr [rsi + 1], 0x5c
    jne .loop

    # 7. Emit a single literal '\' (0x5c) and skip both input bytes
    mov rax, 1
    push rsi
    push 0x5c
    mov rsi, rsp
    syscall
    pop rax
    pop rsi

    add rsi, 2
    jmp .loop

.backslash_n:
    # 8. Emit a single newline (0x0a) and skip both '\' and 'n'
    mov rax, 1
    push rsi
    push 0x0a
    mov rsi, rsp
    syscall
    pop rax
    pop rsi

    add rsi, 2
    jmp .loop

.percent:
    # 9. Check for '%d' decimal marker or '%%' doubled percent sign
    cmp byte ptr [rsi + 1], 'd'
    je .percent_d

    cmp byte ptr [rsi + 1], 0x25
    jne .loop

    # 10. Emit a single literal '%' (0x25) and skip both input bytes
    mov rax, 1
    push rsi
    push 0x25
    mov rsi, rsp
    syscall
    pop rax
    pop rsi

    add rsi, 2
    jmp .loop

.percent_d:
    # 11. Save format pointer in r12, fetch current argv entry via r13, and advance r13 by 8
    mov r12, rsi
    lea rbx, [rsp + r13]
    mov rdi, [rbx]
    add r13, 8
    call atoi
    mov rdi, rax

    # 12. Format signed integer via itoa into a 32-byte stack buffer
    sub rsp, 32
    mov rsi, rsp
    call itoa

    # 13. Write formatted decimal digits to stdout (fd = 1)
    mov rdx, rax
    mov rdi, 1
    mov rsi, rsp
    mov rax, 1
    syscall

    # 14. Clean up stack buffer, restore format cursor/write state, and skip '%d'
    add rsp, 32
    mov rsi, r12
    mov rdx, 1
    add rsi, 2
    jmp .loop
