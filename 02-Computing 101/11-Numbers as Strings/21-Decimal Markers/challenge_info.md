# Challenge Documentation: `decimal-markers`

## 🛠️ Challenge Overview & Target Track
- **Module:** `numbers-as-strings` (`computing-101`)
- **Challenge Name:** `decimal-markers`
- **Objective:** Extend the x86-64 format string output program (`print` assembled from `print.s`, linked with `atoi.o` and `itoa.o`) so scanning `argv[1]` (`[rsp + 16]`) translates a `%d` marker (`0x25` followed by `'d'`) by parsing `argv[2]` (`[rsp + 24]`) as a signed integer via `atoi`, formatting it as decimal text via `itoa` into a 32-byte stack buffer, writing all `rax` bytes to stdout (`fd = 1`) via `sys_write` (`rax = 1`), restoring register state and advancing past `%d`, while keeping `\n`, `\\`, `%%`, literal text, and clean exit (`sys_exit` status `0`).

---

## 🔬 Low-Level Mechanics & `%d` Marker Formatting

1. **Preserving Format Cursor & Syscall State:** Before calling `atoi` and `itoa` (which clobber caller-saved/scratch registers and modify `rsi`/`rdx`), `.percent_d` saves the current format string pointer in `r12`.
2. **Argument Conversion & Stack Buffer Formatting:** Dereferences `argv[2]` from `[rsp + 24]` into `rdi`, calls `atoi` to obtain the signed 64-bit integer in `rax`, passes that value in `rdi` to `itoa`, and points `rsi` to a 32-byte stack buffer (`sub rsp, 32`) to receive the ASCII representation and byte count in `rax`.
3. **Output, Stack Deallocation & Marker Advance:** Moves `rax` to `rdx` (byte length) and `rsp` to `rsi` (buffer base) with `rdi = 1` (`stdout`) to invoke `sys_write` (`rax = 1`), reclaims the 32-byte scratch space (`add rsp, 32`), restores `rsi` from `r12` and `rdx` to `1`, and advances `rsi` by `2` (`add rsi, 2`) to skip both `%` and `d`.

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

    # 4. Write ordinary character to stdout and advance cursor by 1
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
    # 11. Save format pointer in r12 and parse argv[2] via atoi
    mov r12, rsi
    mov rbx, [rsp + 24]
    mov rdi, rbx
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

    # 14. Clean up stack buffer, restore loop state, and skip '%d'
    add rsp, 32
    mov rsi, r12
    mov rdx, 1
    add rsi, 2
    jmp .loop
