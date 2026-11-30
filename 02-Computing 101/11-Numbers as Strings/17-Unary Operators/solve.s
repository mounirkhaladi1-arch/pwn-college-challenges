.intel_syntax noprefix
.global _start

_start:
    # 1. Branch on argc at [rsp]: 4 = binary, 3 = unary
    cmp qword ptr [rsp], 4
    je binary_op
    cmp qword ptr [rsp], 3
    je unary_op
    jmp .error

binary_op:
    # 2a. Verify binary operator is a single character
    mov r14, [rsp + 24]         # argv[2] (<op>)
    cmp byte ptr [r14 + 1], 0   # must be null-terminated after 1 char
    jne .error

    # 3a. Parse left (argv[1]) and right (argv[3]) operands
    mov rdi, [rsp + 16]         # argv[1] (<a>)
    call atoi
    mov r13, rax                # r13 = a

    mov rdi, [rsp + 32]         # argv[3] (<b>)
    call atoi                   # rax = b

    # 4a. Dispatch binary arithmetic and bitwise operators
    cmp byte ptr [r14], '+'
    je .do_add
    cmp byte ptr [r14], '-'
    je .do_sub
    cmp byte ptr [r14], '*'
    je .do_imul
    cmp byte ptr [r14], '|'
    je .do_or
    cmp byte ptr [r14], '^'
    je .do_xor
    cmp byte ptr [r14], '&'
    je .do_and
    jmp .error

unary_op:
    # 2b. Verify unary operator is a single character
    mov r14, [rsp + 16]         # argv[1] (<op>)
    cmp byte ptr [r14 + 1], 0   # must be null-terminated after 1 char
    jne .error

    # 3b. Parse single operand (argv[2])
    mov rdi, [rsp + 24]         # argv[2] (<a>)
    call atoi
    mov r13, rax                # r13 = a

    # 4b. Dispatch unary '-' (neg) and '~' (not)
    cmp byte ptr [r14], '-'
    je .do_neg
    cmp byte ptr [r14], '~'
    je .do_not
    jmp .error

.do_neg:
    neg r13                     # r13 = -a
    jmp .done

.do_not:
    not r13                     # r13 = ~a
    jmp .done

.do_or:
    or r13, rax                 # r13 = a | b
    jmp .done

.do_xor:
    xor r13, rax                # r13 = a ^ b
    jmp .done

.do_and:
    and r13, rax                # r13 = a & b
    jmp .done

.do_imul:
    imul r13, rax               # r13 = a * b
    jmp .done

.do_add:
    add r13, rax                # r13 = a + b
    jmp .done

.do_sub:
    sub r13, rax                # r13 = a - b

.done:
    # 5. Convert r13 to text via itoa on stack buffer and write to stdout
    sub rsp, 32                 # allocate 32-byte scratch buffer on stack
    mov rdi, r13                # 1st arg to itoa: final result
    mov rsi, rsp                # 2nd arg to itoa: buffer address
    call itoa                   # returns byte length in rax

    mov rdx, rax                # sys_write count
    mov rsi, rsp                # sys_write buffer
    mov rdi, 1                  # stdout
    mov rax, 1                  # sys_write
    syscall

    mov rax, 60                 # sys_exit
    xor rdi, rdi                # status 0
    syscall

.error:
    mov rdi, 1                  # exit status 1
    mov rax, 60                 # sys_exit
    syscall
