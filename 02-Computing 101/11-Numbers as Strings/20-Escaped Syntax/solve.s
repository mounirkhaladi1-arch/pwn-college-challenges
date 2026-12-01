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
