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

    # 8. Allocate 256-byte stack buffer and read incoming HTTP request via sys_read (rax = 0)
    sub rsp, 256
    mov rdi, r9
    mov rsi, rsp
    mov rdx, 256
    mov rax, 0
    syscall

    # 9. Write 19-byte static HTTP response to client socket via sys_write (rax = 1)
    mov rdi, r9
    lea rsi, [rip+http_response]
    mov rdx, 19
    mov rax, 1
    syscall

    # 10. Close accepted client socket fd in r9 via sys_close (rax = 3)
    mov rdi, r9
    mov rax, 3
    syscall

    # 11. Exit cleanly with status 0 via sys_exit (rax = 60)
    xor rdi, rdi
    mov rax, 60
    syscall

http_response:
    .asciz "HTTP/1.0 200 OK\r\n\r\n"
