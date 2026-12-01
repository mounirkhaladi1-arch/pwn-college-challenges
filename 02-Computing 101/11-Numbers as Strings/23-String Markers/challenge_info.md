# Challenge Documentation: `string-markers`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `string-markers`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`, linked with `atoi.o` and `itoa.o`) to support `%s` string format markers (`0x25` followed by `'s'`) alongside `%d`, `\n`, `\\`, `%%`, and literal characters, measuring each `%s` argument string's length up to its null terminator (`0x00`), writing all bytes literally to stdout (`fd = 1`) via `sys_write` (`rax = 1`) without re-parsing escapes or format markers inside the inserted string, advancing the shared `argv` cursor (`r13`), and exiting cleanly with status `0`.

---

## 🔬 Low-Level Mechanics & `%s` String Insertion

1. **Null-Terminated String Length Scan (`.str_loop`):** On matching `%s`, `.percent_s` saves the format cursor `rsi` in `r12`, loads the next argument pointer `rbx = [rsp + r13]`, zeroes `rcx`, and loops while `byte ptr [rbx + rcx] != 0`, incrementing `rcx` to compute exact byte length (including empty strings `""` where `rcx = 0` and literal `\` or `%` bytes inside the argument).
2. **Direct Literal `sys_write`:** Sets `rdi = 1` (`stdout`), `rdx = rcx` (computed string length), and `rsi = rbx` (string pointer), then invokes `sys_write` (`rax = 1`) to emit the argument bytes verbatim without interpreting escapes or markers inside them.
3. **Shared `argv` Cursor & Format Cursor Advance:** Increments `r13` by `8` (`add r13, 8`) so subsequent `%s` and `%d` markers consume the next `argv` slot in order, restores `rsi` from `r12` and `rdx` to `1`, and advances `rsi` by `2` (`add rsi, 2`) past `%s`.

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
    # 9. Dispatch on '%d', '%s', or '%%' doubled percent sign
    cmp byte ptr [rsi + 1], 'd'
    je .percent_d

    cmp byte ptr [rsi + 1], 's'
    je .percent_s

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
    # 11. Save format pointer in r12, fetch argv entry via r13, and advance r13 by 8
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

.percent_s:
    # 15. Save format pointer in r12 and load target string pointer from [rsp + r13]
    mov r12, rsi
    mov rbx, [rsp + r13]
    xor rcx, rcx

.str_loop:
    # 16. Measure string length until null terminator byte (0x00)
    cmp byte ptr [rbx + rcx], 0
    je .str_done
    inc rcx
    jmp .str_loop

.str_done:
    # 17. Write literal string bytes directly to stdout (fd = 1)
    mov rdi, 1
    mov rdx, rcx
    mov rsi, rbx
    mov rax, 1
    syscall

    # 18. Advance argv offset r13 by 8, restore format cursor/write state, and skip '%s'
    mov rdx, 1
    add r13, 8
    mov rsi, r12
    add rsi, 2
    jmp .loop
