# Challenge Documentation: `socket`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `socket`
- **Objective:** Write an x86-64 assembly program (`solve.s`) that creates a TCP IPv4 socket via Linux `sys_socket` (`rax = 41`, `rdi = 2` for `AF_INET`, `rsi = 1` for `SOCK_STREAM`, `rdx = 0` for `IPPROTO_IP`), exits cleanly with status `0` via `sys_exit` (`rax = 60`, `rdi = 0`), assembles and links into `solve`, and passes `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & `sys_socket` (`syscall 41`)

1. **Resolving C Socket Constants:** C macros like `AF_INET` (`2`) and `SOCK_STREAM` (`1`) are defined in system headers under `/usr/include` (e.g., `<sys/socket.h>`) and expanded via preprocessor (`gcc -E`) rather than passed directly as symbol names in assembly.
2. **System Call ABI (`sys_socket`, syscall number `41`):** On x86-64 Linux, `syscall` number `41` (`sys_socket`) takes domain in `rdi` (`2` = `AF_INET`), type in `rsi` (`1` = `SOCK_STREAM`), and protocol in `rdx` (`0` = `IPPROTO_IP`), returning a new socket file descriptor (`3`) in `rax` (avoiding `rax = 42`, which is `sys_connect`).
3. **Clean Exit (`sys_exit`, syscall number `60`):** Sets `rdi = 0` (`xor rdi, rdi`) and invokes `sys_exit` (`rax = 60`) after socket creation.

---

## 💻 Source Implementation (`solve.s`)

```assembly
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
