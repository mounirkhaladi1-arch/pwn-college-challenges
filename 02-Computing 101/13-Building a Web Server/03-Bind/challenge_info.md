# Challenge Documentation: `bind`

## 🛠️ Challenge Overview & Target Track
- **Module:** `building-a-web-server`
- **Challenge Name:** `bind`
- **Objective:** Write an x86-64 assembly program (`solve.s`) that creates a TCP IPv4 socket via `sys_socket` (`rax = 41`), constructs a 16-byte `struct sockaddr_in` on the stack (`AF_INET = 2`, big-endian network byte order port `80` -> `0x5000`, IPv4 address `0.0.0.0` -> `0`, and 8 zero padding bytes), binds the socket to `0.0.0.0:80` via `sys_bind` (`rax = 49`, `addrlen = 16`), exits cleanly with status `0` via `sys_exit` (`rax = 60`), and passes `/challenge/run solve`.

---

## 🔬 Low-Level Mechanics & `struct sockaddr_in` / `sys_bind` (`syscall 49`)

1. **Socket Creation (`sys_socket`, syscall `41`):** Sets `rdi = 2` (`AF_INET`), `rsi = 1` (`SOCK_STREAM`), and `rdx = 0` (`xor rdx, rdx`), returning socket file descriptor `3` in `rax`.
2. **Stack-Allocated `struct sockaddr_in` (16 bytes, Network Byte Order):** Allocates 16 bytes on the stack (`sub rsp, 16`) and populates:
   - `[rsp + 0..1]` (`word`): `2` (`AF_INET`)
   - `[rsp + 2..3]` (`word`): `0x5000` (port `80` = `0x0050` in big-endian network byte order, stored as bytes `00 50`)
   - `[rsp + 4..7]` (`dword`): `0` (`0.0.0.0` / `INADDR_ANY`)
   - `[rsp + 8..15]` (`qword`): `0` (zero padding)
3. **Binding & Clean Exit (`sys_bind` = `49`, `sys_exit` = `60`):** Passes socket `fd` in `rdi` (`mov rdi, rax`), pointer to `sockaddr_in` in `rsi` (`mov rsi, rsp`), and address length `16` in `rdx`, invokes `sys_bind` (`rax = 49`), then zeroes `rdi` and invokes `sys_exit` (`rax = 60`).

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

    # 3. Bind socket fd (rdi) to sockaddr_in at rsp (rsi) with length 16 (rdx) via sys_bind (49)
    mov rdi, rax
    mov rsi, rsp
    mov rdx, 16
    mov rax, 49
    syscall

    # 4. Exit cleanly with status 0 via sys_exit (rax = 60)
    xor rdi, rdi
    mov rax, 60
    syscall
