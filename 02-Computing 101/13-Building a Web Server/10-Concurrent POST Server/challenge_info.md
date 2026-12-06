# Challenge Documentation: `concurrent-post-server`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `concurrent-post-server`
- **Objective:** Extend the concurrent HTTP server in `solve.s` (`sys_socket` `41`, `sys_bind` `49` on `0.0.0.0:80`, `sys_listen` `50`, `server_loop` with `sys_accept` `43` and `sys_fork` `57`) so each child process reads up to 512 bytes of an incoming HTTP POST request from client socket `4` (`sys_read`, `rax = 0`), extracts and null-terminates the target file path (`0x20` delimiters in `r12`), locates the `\r\n\r\n` header/body separator (`0x0a0d0a0d`), computes the body byte count (`r14`), opens the target file with `O_WRONLY|O_CREAT` (`65` / `0x41`) and mode `0777` (`0x1ff`) via `sys_open` (`rax = 2`, receiving fd `3`), writes the POST body to file fd `3` (`sys_write`, `rax = 1`), closes file fd `3` (`sys_close`, `rax = 3`), writes `"HTTP/1.0 200 OK\r\n\r\n"` (19 bytes) to client socket `4` (`sys_write`, `rax = 1`), and exits cleanly with status `0` (`sys_exit`, `rax = 60`).

---

## 🔬 Low-Level Mechanics & POST Body Parsing / File Write in Child Process

1. **Path Extraction & `\r\n\r\n` Body Delimiter Scanning:** After `sys_read` (`rax = 0`) stores the total received byte count in `r14` and reads up to 512 bytes into `[rsp]`, `start_loop` and `null_loop` isolate and null-terminate (`0`) the requested path at `r12`. Then `body_loop` scans for the 4-byte little-endian sequence `0x0a0d0a0d` (`\r\n\r\n`), advances `rbx` by `4` (`body_start`) to set the body start pointer `r13`, and computes the body byte length via `sub rbx, rsp` followed by `sub r14, rbx` (subtracting header/prefix bytes up to `rbx` from total read length `r14`).
2. **Opening Target File with `O_WRONLY|O_CREAT` & Mode `0777` (`sys_open`, syscall `2`):** Passes `rdi = r12` (path), `rsi = 65` (`O_WRONLY = 1` bitwise-OR `O_CREAT = 64` -> `0x41`), and `rdx = 0x1ff` (`0777` octal permissions) to `sys_open` (`rax = 2`), reusing file descriptor `3` after the child closes listening socket `3`.
3. **Writing File Payload, Closing File & Responding to Client:** Writes `r14` bytes from `r13` to file descriptor `3` via `sys_write` (`rax = 1`), closes file descriptor `3` (`sys_close`, `rax = 3`), writes the 19-byte `"HTTP/1.0 200 OK\r\n\r\n"` response to client socket `4` (`sys_write`, `rax = 1`), and exits with status `0` (`sys_exit`, `rax = 60`).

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

    # 5. Reserve 512 bytes on stack for incoming HTTP request buffer
    sub rsp, 512

server_loop:
    # 6. Accept incoming client connection on fd 3 with NULL addr/addrlen via sys_accept (43)
    mov rdi, 3
    xor rsi, rsi
    xor rdx, rdx
    mov rax, 43
    syscall

    # 7. Fork process via sys_fork (rax = 57); jump to child_process when rax == 0
    mov rax, 57
    syscall
    cmp rax, 0
    je child_process

    # 8. Parent closes accepted client fd 4 via sys_close (3) and loops back to server_loop
    mov rdi, 4
    mov rax, 3
    syscall
    jmp server_loop

child_process:
    # 9. Child closes listening socket fd 3 via sys_close (3)
    mov rdi, 3
    mov rax, 3
    syscall

    # 10. Read up to 512 bytes of HTTP POST request from client fd 4; save byte count in r14
    mov rdi, 4
    mov rsi, rsp
    mov rdx, 512
    mov rax, 0
    syscall
    mov r14, rax

    # 11. Scan request line for first space (0x20) to locate start of target path in r12
    mov rbx, rsp

start_loop:
    cmp byte ptr [rbx], 0x20
    je mark_path
    inc rbx
    jmp start_loop

mark_path:
    inc rbx
    mov r12, rbx

    # 12. Scan to trailing space (0x20) after path and overwrite with null byte (0)
null_loop:
    cmp byte ptr [rbx], 0x20
    je mark_null
    inc rbx
    jmp null_loop

mark_null:
    mov byte ptr [rbx], 0

    # 13. Scan forward for \r\n\r\n (0x0a0d0a0d) to find start of POST body in r13
body_loop:
    cmp dword ptr [rbx], 0x0a0d0a0d
    je body_start
    inc rbx
    jmp body_loop

body_start:
    add rbx, 4
    mov r13, rbx

    # 14. Open target file path in r12 with O_WRONLY|O_CREAT (65) and mode 0777 (0x1ff) via sys_open (2)
    mov rdi, r12
    mov rsi, 65
    mov rdx, 0x1ff
    mov rax, 2
    syscall

    # 15. Compute POST body byte length in r14 by subtracting offset (rbx - rsp) from total read bytes
    sub rbx, rsp
    sub r14, rbx

    # 16. Write r14 body bytes from r13 to opened file fd 3 via sys_write (1)
    mov rdi, 3
    mov rsi, r13
    mov rdx, r14
    mov rax, 1
    syscall

    # 17. Close file descriptor 3 via sys_close (3)
    mov rdi, 3
    mov rax, 3
    syscall

    # 18. Write 19-byte HTTP/1.0 response header to client fd 4 via sys_write (1)
    mov rdi, 4
    lea rsi, [rip+header]
    mov rdx, 19
    mov rax, 1
    syscall

    # 19. Child exits cleanly with status 0 via sys_exit (60)
    xor rdi, rdi
    mov rax, 60
    syscall

header:
    .asciz "HTTP/1.0 200 OK\r\n\r\n"
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble source into object file
as -o solve.o solve.s

# 2. Link object file into standalone executable
ld -o solve solve.o

# 3. Run official challenge runner against executable
/challenge/run solve
```
