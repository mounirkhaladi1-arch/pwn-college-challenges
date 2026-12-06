.intel_syntax noprefix
.global _start

_start:
    # 1. Create TCP IPv4 socket via sys_socket (rax = 41, AF_INET=2, SOCK_STREAM=1, proto=0)
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    mov rax, 41
    syscall

    # 2. Save listening socket file descriptor in r10
    mov r10, rax

    # 3. Allocate 16-byte struct sockaddr_in on stack for 0.0.0.0:80 (network byte order)
    sub rsp, 16
    mov word ptr [rsp], 2
    mov word ptr [rsp + 2], 0x5000
    mov dword ptr [rsp + 4], 0
    mov qword ptr [rsp + 8], 0

    # 4. Bind socket fd (rdi) to sockaddr_in at rsp (rsi) with length 16 (rdx) via sys_bind (49)
    mov rdi, rax
    mov rsi, rsp
    mov rdx, 16
    mov rax, 49
    syscall

    # 5. Mark listening socket fd in r10 as passive with backlog 0 via sys_listen (rax = 50)
    mov rdi, r10
    mov rsi, 0
    mov rax, 50
    syscall

    # 6. Accept incoming connection on r10 with NULL addr/addrlen via sys_accept (rax = 43)
    mov rdi, r10
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 43
    syscall

    # 7. Save accepted client socket file descriptor in r9
    mov r9, rax

    # 8. Exit cleanly with status 0 via sys_exit (rax = 60)
    xor rdi, rdi
    mov rax, 60
    syscall
