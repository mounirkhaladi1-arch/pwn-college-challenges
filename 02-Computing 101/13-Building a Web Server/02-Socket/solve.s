.intel_syntax noprefix
.global _start

_start:
    # 1. Set socket arguments: AF_INET (2), SOCK_STREAM (1), and default protocol IPPROTO_IP (0)
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0

    # 2. Invoke sys_socket (syscall 41) to create the TCP IPv4 socket
    mov rax, 41
    syscall

    # 3. Exit cleanly with status code 0 via sys_exit (syscall 60)
    xor rdi, rdi
    mov rax, 60
    syscall
