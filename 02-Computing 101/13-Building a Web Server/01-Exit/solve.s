.intel_syntax noprefix
.global _start

_start:
    # 1. Set exit status code to 0 in rdi
    xor rdi, rdi

    # 2. Invoke sys_exit (syscall 60)
    mov rax, 60
    syscall
