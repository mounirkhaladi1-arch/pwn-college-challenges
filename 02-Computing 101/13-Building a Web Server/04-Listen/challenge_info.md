# Challenge Documentation: `listen`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `listen`
- **Objective:** Extend `solve.s` after `sys_socket` (`rax = 41`) and `sys_bind` (`rax = 49` on `0.0.0.0:80`) to mark the bound socket file descriptor as passive and listening for incoming connections via `sys_listen` (`rax = 50`, `rdi = sockfd`, `rsi = 0` backlog), exit cleanly with status `0` via `sys_exit` (`rax = 60`), assemble and link into `solve`, and pass `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & `sys_listen` (`syscall 50`)

1. **Preserving Socket File Descriptor (`r10`):** Saving `rax` (returned socket file descriptor `3`) into `r10` (`mov r10, rax`) keeps the descriptor intact across `sys_bind` (`rax = 49`) so `sys_listen` can pass it in `rdi`.
2. **Passive Socket Transition (`sys_listen`, syscall `50`):** Sets `rdi = r10` (listening socket file descriptor) and `rsi = 0` (connection queue backlog), then executes `syscall` with `rax = 50` to transition the bound socket into listening state (`listen(3, 0) = 0`).
3. **Clean Process Termination (`sys_exit`, syscall `60`):** Zeroes `rdi` (`xor rdi, rdi`) and invokes `sys_exit` (`rax = 60`) after `sys_listen` completes.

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

    # 2. Save returned socket file descriptor in r10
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

    # 5. Mark socket fd in r10 as listening with backlog 0 via sys_listen (rax = 50)
    mov rdi, r10
    mov rsi, 0
    mov rax, 50
    syscall

    # 6. Exit cleanly with status 0 via sys_exit (rax = 60)
    xor rdi, rdi
    mov rax, 60
    syscall
