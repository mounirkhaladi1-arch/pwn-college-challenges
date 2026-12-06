# Challenge Documentation: `static-response`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `static-response`
- **Objective:** Extend `solve.s` after `sys_socket` (`rax = 41`), `sys_bind` (`rax = 49` on `0.0.0.0:80`), `sys_listen` (`rax = 50`, backlog `0`), and `sys_accept` (`rax = 43`, client fd saved in `r9`) to read up to 256 bytes of the incoming HTTP request from the client socket into a stack buffer (`sub rsp, 256`), write the 19-byte response `"HTTP/1.0 200 OK\r\n\r\n"` via `sys_write` (`rax = 1`, `rdx = 19`), close the client socket via `sys_close` (`rax = 3`, `rdi = r9`), exit cleanly with status `0` via `sys_exit` (`rax = 60`), assemble and link into `solve`, and pass `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & Request/Response Syscalls (`read`, `write`, `close`)

1. **Stack Buffer for `sys_read` (`syscall 0`):** Pointing `rsi` at a read-only `.rodata`/code label (`[rip+path]`) failed with `EFAULT` (`Bad address`) because the target page is not writable. Allocating 256 bytes on the stack (`sub rsp, 256`) and passing `rsi = rsp`, `rdx = 256`, and `rdi = r9` lets `sys_read` (`rax = 0`) receive the client's HTTP request cleanly.
2. **Sending Static HTTP Response (`sys_write`, syscall `1`):** Passing `rdi = r9` (client socket fd), `rsi` pointing to `"HTTP/1.0 200 OK\r\n\r\n"`, and `rdx = 19` (exact byte length of the status line plus blank line `\r\n\r\n`) transmits the complete 19-byte HTTP/1.0 response.
3. **Closing Client Socket & Clean Exit (`sys_close` = `3`, `sys_exit` = `60`):** Invoking `sys_close` (`rax = 3`) with `rdi = r9` closes the connected client socket (`close(4) = 0`), followed by `xor rdi, rdi` and `sys_exit` (`rax = 60`).

---

## 💻 Source Implementation (`solve.s`)

```assembly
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
