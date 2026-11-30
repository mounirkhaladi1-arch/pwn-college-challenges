.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc == 4 (program_name, <a>, <op>, <b>)
    cmp qword ptr [rsp], 4
    jne .error

    # 2. Verify operator is 1 char long and check '+', '-', or '*'
    mov r14, [rsp + 24]         # argv[2] (<op>)
    cmp byte ptr [r14 + 1], 0   # must be null-terminated after 1 char
    jne .error

    # 3. Convert <a> and <b> to 64-bit integers
    mov rdi, [rsp + 16]         # argv[1] (<a>)
    call atoi
    mov r13, rax                # r13 = a

    mov rdi, [rsp + 32]         # argv[3] (<b>)
    call atoi                   # rax = b

    # 4. Dispatch on '+', '-', or '*'
    cmp byte ptr [r14], '+'
    je .do_add
    cmp byte ptr [r14], '-'
    je .do_sub
    cmp byte ptr [r14], '*'
    je .do_imul
    jmp .error

.do_imul:
    imul r13, rax               # r13 = a * b (signed 64-bit product)
    jmp .done

.do_add:
    add r13, rax                # r13 = a + b
    jmp .done

.do_sub:
    sub r13, rax                # r13 = a - b

.done:
    sub rsp, 32                 # allocate scratch buffer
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
    mov rdi, 1
    mov rax, 60
    syscall
