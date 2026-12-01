# Challenge Documentation: `hex-byte-escapes`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `hex-byte-escapes`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`, linked with `atoi.o` and `itoa.o`) so scanning `argv[1]` (`[rsp + 16]`) decodes four-byte `\xNN` hexadecimal escapes (`0x5c`, `'x'`, followed by two ASCII hex digits `'0'..'9'`, `'A'..'F'`, `'a'..'f'`) into a single raw byte `(high_nibble << 4) | low_nibble` written to stdout (`fd = 1`) via `sys_write` (`rax = 1`), advancing the format cursor by `4` bytes while preserving `%d`, `%s`, `\n`, `\\`, `%%`, literal characters, and clean exit (`sys_exit` status `0`).

---

## 🔬 Low-Level Mechanics & Hex Escape Decoding

1. **Escape Dispatch (`\xNN`):** Inside `.backslash`, checking `cmp byte ptr [rsi + 1], 'x'` branches to `.backslash_x`. The format cursor is saved in `r12` so `rsi` can be repurposed for `sys_write`.
2. **ASCII-to-Nibble Conversion (`hex_to_nibble`):** Converts an ASCII hex character in `al` into a `0..15` nibble:
   - `'0'..'9'` (`cmp al, '9'; jbe .is_digit`): subtracts `'0'` (`0x30`).
   - `'A'..'F'` (`cmp al, 'F'; jbe .is_upper`): subtracts `'A'` (`0x41`) and adds `10`.
   - `'a'..'f'`: subtracts `'a'` (`0x61`) and adds `10`.
3. **Byte Assembly & Four-Byte Advance:** Reads `[rsi + 2]` into `al`, calls `hex_to_nibble`, shifts left by `4` (`shl al, 4`) into `bl`; reads `[rsi + 3]` into `al`, calls `hex_to_nibble`, combines via `or bl, al` (including `0x00` null bytes as raw output bytes), pushes `rbx` onto the stack, writes `1` byte from `rsp` to `fd = 1` via `sys_write` (`rax = 1`), pops `rbx`, restores `rsi = r12` and `rdx = 1`, and advances `rsi` by `4` (`add rsi, 4`).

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
    # 6. Dispatch on '\n', '\xNN', or '\\' doubled backslash
    cmp byte ptr [rsi + 1], 'n'
    je .backslash_n

    cmp byte ptr [rsi + 1], 'x'
    je .backslash_x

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

.backslash_x:
    # 19. Save format cursor and parse high and low ASCII hex nibbles from [rsi + 2..3]
    mov r12, rsi

    mov al, [rsi + 2]
    call hex_to_nibble
    shl al, 4
    mov bl, al

    mov al, [rsi + 3]
    call hex_to_nibble
    or bl, al

    # 20. Push assembled byte onto stack and write 1 byte to stdout (fd = 1)
    push rbx
    mov rdi, 1
    mov rdx, 1
    mov rsi, rsp
    mov rax, 1
    syscall
    pop rbx

    # 21. Restore loop state and advance format cursor by 4 bytes ('\xNN')
    mov rdx, 1
    mov rsi, r12
    add rsi, 4
    jmp .loop

hex_to_nibble:
    # 22. Convert ASCII hex digit in al ('0'..'9', 'A'..'F', 'a'..'f') to 0..15 in al
    cmp al, '9'
    jbe .is_digit

    cmp al, 'F'
    jbe .is_upper

    sub al, 'a'
    add al, 10
    ret

.is_upper:
    sub al, 'A'
    add al, 10
    ret

.is_digit:
    sub al, '0'
    ret
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble object files
as -o atoi.o atoi.s
as -o itoa.o itoa.s
as -g -o print.o print.s

# 2. Link object files into standalone executable
ld -o print print.o atoi.o itoa.o

# 3. Run official challenge check against executable
/challenge/check print
```
