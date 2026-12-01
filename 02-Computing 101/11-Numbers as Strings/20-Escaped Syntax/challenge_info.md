# Challenge Documentation: `escaped-syntax`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `escaped-syntax`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`) so scanning `argv[1]` (`[rsp + 16]`) translates doubled syntax bytes (`\\` -> `0x5c` and `%%` -> `0x25`) into single literal bytes written to stdout (`fd = 1`), alongside `\n` (`0x5c` + `'n'` -> `0x0a`), ordinary characters, and null-terminated exit handling (`sys_exit` status `0`).

---

## 🔬 Low-Level Mechanics & Doubled Syntax Byte Handling

1. **Backslash Dispatch (`0x5c`):** When `byte ptr [rsi]` equals `0x5c` (`'\'`), `.backslash` inspects `byte ptr [rsi + 1]`. Matching `'n'` jumps to `.backslash_n` to emit newline `0x0a`; matching `0x5c` (`'\\'`) emits a single backslash byte `0x5c`; any other follow-up byte jumps back to `.loop` to print the literal byte normally.
2. **Percent Dispatch (`0x25`):** When `byte ptr [rsi]` equals `0x25` (`'%'`), `.percent` checks `byte ptr [rsi + 1]` for `0x25` (`'%'`). On a match, it emits a single percent byte `0x25` and advances `rsi` by `2`; otherwise it jumps back to `.loop` to handle the current byte normally.
3. **Stack-Backed Write & Advance:** Each escaped or doubled byte pushes `rsi`, pushes the target single byte (`0x0a`, `0x5c`, or `0x25`), points `rsi` to `rsp`, invokes `sys_write` (`rax = 1`, `rdi = 1`, `rdx = 1`), pops the temporary value and original pointer (`pop rax`, `pop rsi`), and executes `add rsi, 2` to consume both input bytes.

---

## 💻 Source Implementation (`print.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc >= 2 before reading argv[1] at [rsp + 16]
    cmp qword ptr [rsp], 2
    jl .done

    # 2. Initialize format string cursor (rsi) and stdout 1-byte write parameters
    mov rsi, [rsp + 16]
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
    # 9. Check for '%%' doubled percent sign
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
