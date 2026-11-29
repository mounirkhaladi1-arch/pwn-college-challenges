.intel_syntax noprefix
.global _start

_start:
    mov r12, [rsp]          # r12 = argc
    dec r12                 # r12 = argc - 1 (number of args to sum)
    lea rbx, [rsp + 16]     # rbx = pointer to argv[1]
    xor r13, r13            # r13 = 0 (running total)

.arg_loop:
    cmp r12, 0
    je .done
    mov rdi, [rbx]          # dereference argv[i] string pointer
    call atoi               # convert string to integer in rax
    add r13, rax            # add to running total
    add rbx, 8              # move to next argv pointer
    dec r12                 # decrement remaining count
    jmp .arg_loop

.done:
    sub rsp, 32             # allocate 32-byte scratch buffer on the stack
    mov rdi, r13            # 1st arg to itoa: final sum
    mov rsi, rsp            # 2nd arg to itoa: buffer address
    call itoa               # writes text to [rsp], returns byte length in rax

    mov rdx, rax            # sys_write count = byte length returned by itoa
    mov rsi, rsp            # sys_write buffer = stack scratchpad
    mov rdi, 1              # sys_write fd = 1 (stdout)
    mov rax, 1              # syscall 1 = sys_write
    syscall

    mov rax, 60             # syscall 60 = sys_exit
    xor rdi, rdi            # exit status = 0
    syscall
