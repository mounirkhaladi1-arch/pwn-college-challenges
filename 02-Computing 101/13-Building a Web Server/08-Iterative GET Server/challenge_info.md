# Challenge Documentation: `iterative-get-server`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `iterative-get-server`
- **Objective:** Extend the HTTP GET server in `solve.s` (`sys_socket`, `sys_bind` on `0.0.0.0:80`, `sys_listen`) with an accept/request/response loop (`server_loop`) that repeatedly calls `sys_accept` (`rax = 43`), reads the HTTP request (`sys_read`, `rax = 0`), parses and null-terminates the target file path, opens the file read-only (`sys_open`, `rax = 2`, `O_RDONLY = 0`), reads its contents (`sys_read`, `rax = 0`), closes the file descriptor (`sys_close`, `rax = 3`), writes `"HTTP/1.0 200 OK\r\n\r\n"` (19 bytes) followed by the file body to the client socket (`sys_write`, `rax = 1`), closes the client socket (`sys_close`, `rax = 3`), and jumps back to `server_loop` (`jmp server_loop`) to handle subsequent requests until terminated by the harness.

---

## 🔬 Low-Level Mechanics & Iterative Server Loop (`server_loop`)

1. **Persistent Listening Socket & Loop Entry (`server_loop`):** After creating (`sys_socket`, `41`), binding (`sys_bind`, `49`), and listening (`sys_listen`, `50`) on socket descriptor `3`, execution enters `server_loop` before `sys_accept` (`43`) so each completed client connection returns to accept the next incoming request rather than exiting after one client.
2. **Per-Connection Request Parsing, File Read & Response:** For each accepted client socket (`4`), `sys_read` (`0`) reads the HTTP GET line into the stack buffer, `start_loop` and `null_loop` isolate and null-terminate (`0`) the requested path (`r12`), `sys_open` (`2`) opens it with `O_RDONLY` (`0`), `sys_read` (`0`) loads up to 256 bytes onto the stack (saving byte count in `r13`), and `sys_close` (`3`) releases the file descriptor.
3. **Writing Response, Closing Client & Looping (`jmp server_loop`):** Writes the 19-byte HTTP/1.0 header and `r13` bytes of file data to client socket `4` via `sys_write` (`1`), closes client socket `4` via `sys_close` (`3`), and loops back via `jmp server_loop`.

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

    # 2. Allocate 16-byte struct sockaddr_in on stack for 0.0.0.0:80 (network byte order)
    sub rsp, 16
    mov word ptr [rsp], 2
    mov word ptr [rsp + 2], 0x5000
    mov dword ptr [rsp + 4], 0
    mov qword ptr [rsp + 8], 0

    # 3. Bind socket fd in rax to sockaddr_in at rsp with length 16 via sys_bind (49)
    mov rdi, rax
    mov rsi, rsp
    mov rdx, 16
    mov rax, 49
    syscall

    # 4. Mark listening socket fd 3 as passive with backlog 0 via sys_listen (50)
    mov rdi, 3
    mov rsi, 0
    mov rax, 50
    syscall

    # 5. Allocate reusable stack buffers for HTTP request and file contents
    sub rsp, 256
    mov r14, rsp
    sub rsp, 256
    mov r15, rsp

server_loop:
    # 6. Accept incoming client connection on fd 3 with NULL addr/addrlen via sys_accept (43)
    mov rdi, 3
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 43
    syscall
    mov r9, rax

    # 7. Read HTTP request from accepted client socket in r9 via sys_read (0)
    mov rdi, r9
    mov rsi, r14
    mov rdx, 256
    mov rax, 0
    syscall

    # 8. Scan request line for first space (0x20) to locate start of path in r12
    mov rbx, r14

start_loop:
    cmp byte ptr [rbx], 0x20
    je mark_path
    inc rbx
    jmp start_loop

mark_path:
    inc rbx
    mov r12, rbx

    # 9. Scan to trailing space (0x20) after path and overwrite with null byte (0)
null_loop:
    cmp byte ptr [rbx], 0x20
    je mark_null
    inc rbx
    jmp null_loop

mark_null:
    mov byte ptr [rbx], 0

    # 10. Open requested file path in r12 with O_RDONLY (0) via sys_open (2)
    mov rdi, r12
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 2
    syscall

    # 11. Read up to 256 bytes from opened file into r15 via sys_read (0) and save count in r13
    mov rdi, rax
    mov r8, rdi
    mov rsi, r15
    mov rdx, 256
    xor rax, rax
    syscall
    mov r13, rax

    # 12. Close opened file descriptor via sys_close (3)
    mov rdi, r8
    mov rax, 3
    syscall

    # 13. Write 19-byte HTTP/1.0 response header to client socket in r9 via sys_write (1)
    mov rdi, r9
    lea rsi, [rip+header]
    mov rdx, 19
    mov rax, 1
    syscall

    # 14. Write r13 bytes of file content from r15 to client socket in r9 via sys_write (1)
    mov rdi, r9
    mov rsi, r15
    mov rdx, r13
    mov rax, 1
    syscall

    # 15. Close client socket descriptor in r9 via sys_close (3)
    mov rdi, r9
    mov rax, 3
    syscall

    # 16. Loop back to accept the next incoming HTTP request
    jmp server_loop

header:
    .asciz "HTTP/1.0 200 OK\r\n\r\n"
