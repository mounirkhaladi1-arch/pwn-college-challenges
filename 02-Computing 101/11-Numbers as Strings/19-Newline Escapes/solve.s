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
