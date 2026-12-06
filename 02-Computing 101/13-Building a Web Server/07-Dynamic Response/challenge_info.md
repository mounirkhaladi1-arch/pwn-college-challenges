# Challenge Documentation: `dynamic-response`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `dynamic-response`
- **Objective:** Extend `solve.s` after `sys_socket` (`rax = 41`), `sys_bind` (`rax = 49` on `0.0.0.0:80`), `sys_listen` (`rax = 50`, backlog `0`), `sys_accept` (`rax = 43`), and `sys_read` (`rax = 0` into a 256-byte stack buffer) to parse the requested file path between the first two ASCII spaces (`0x20`) in the HTTP request line, null-terminate the path (`0`), open the file read-only (`sys_open`, `rax = 2`, `O_RDONLY = 0`), read up to 256 bytes from the file into a stack buffer (`sys_read`, `rax = 0`), save the byte count in `r13`, close the file descriptor, send `"HTTP/1.0 200 OK\r\n\r\n"` (19 bytes) and the dynamic file contents (`r13` bytes) to the client socket (`sys_write`, `rax = 1`), close the client socket (`sys_close`, `rax = 3`), exit cleanly with status `0` (`sys_exit`, `rax = 60`), and pass `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & HTTP Path Parsing / Dynamic File Serving

1. **Request Line Path Extraction & Null Termination:** Starting at `rbx = rsp`, `start_loop` advances until the first space (`0x20`, after `GET`), increments `rbx` to point at the start of the path (`r12`), then `null_loop` advances to the next space (`0x20`, before `HTTP/1.x`) and writes `0` (`mov byte ptr [rbx], 0`) to form a null-terminated C string path at `r12`.
2. **Opening, Reading & Closing the Requested File (`sys_open` = `2`, `sys_read` = `0`, `sys_close` = `3`):** Invokes `sys_open` (`rax = 2`) with `rdi = r12`, `rsi = 0` (`O_RDONLY`), and `rdx = 0` to obtain file descriptor `5`, reads up to 256 bytes onto the stack via `sys_read` (`rax = 0`), saves the returned byte count in `r13`, and closes descriptor `5` (`sys_close`, `rax = 3`).
3. **Writing HTTP Header + Dynamic Body & Closing Client Socket (`sys_write` = `1`, `sys_close` = `3`):** Sends the 19-byte `"HTTP/1.0 200 OK\r\n\r\n"` header to the client socket (`4`), writes `r13` bytes of file content from `[rsp]` to the client socket, closes descriptor `4`, and exits with status `0` (`sys_exit`, `rax = 60`).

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

    # 5. Accept incoming connection on fd 3 with NULL addr/addrlen via sys_accept (43)
    mov rdi, 3
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 43
    syscall

    # 6. Allocate 256-byte buffer on stack and read HTTP request from client fd 4 via sys_read (0)
    sub rsp, 256
    mov rdi, 4
    mov rsi, rsp
    mov rdx, 256
    mov rax, 0
    syscall

    # 7. Scan request line for first space (0x20) to locate start of path in r12
    mov rbx, rsp

start_loop:
    cmp byte ptr [rbx], 0x20
    je mark_path
    inc rbx
    jmp start_loop

mark_path:
    inc rbx
    mov r12, rbx

    # 8. Scan to trailing space (0x20) after path and overwrite with null byte (0)
null_loop:
    cmp byte ptr [rbx], 0x20
    je mark_null
    inc rbx
    jmp null_loop

mark_null:
    mov byte ptr [rbx], 0

    # 9. Open requested file path in r12 with O_RDONLY (0) via sys_open (2)
    mov rdi, r12
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 2
    syscall

    # 10. Allocate 256-byte buffer on stack, read file contents from fd 5, and save length in r13
    sub rsp, 256
    mov rdi, 5
    mov rsi, rsp
    mov rdx, 256
    xor rax, rax
    syscall
    mov r13, rax

    # 11. Close file descriptor 5 via sys_close (3)
    mov rdi, 5
    mov rax, 3
    syscall

    # 12. Write 19-byte HTTP/1.0 response header to client fd 4 via sys_write (1)
    mov rdi, 4
    lea rsi, [rip+header]
    mov rdx, 19
    mov rax, 1
    syscall

    # 13. Write r13 bytes of file content from stack buffer to client fd 4 via sys_write (1)
    mov rdi, 4
    mov rsi, rsp
    mov rdx, r13
    mov rax, 1
    syscall

    # 14. Close client socket fd 4 via sys_close (3)
    mov rdi, 4
    mov rax, 3
    syscall

    # 15. Exit cleanly with status 0 via sys_exit (60)
    xor rdi, rdi
    mov rax, 60
    syscall

header:
    .asciz "HTTP/1.0 200 OK\r\n\r\n"
