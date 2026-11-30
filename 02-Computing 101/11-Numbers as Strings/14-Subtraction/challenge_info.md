# Challenge Documentation: `subtraction`

## 🛠️ Challenge Overview & Target Track
- **Module:** [numbers-as-strings](https://pwn.college/computing-101/numbers-as-strings/) (`computing-101`)
- **Challenge Name:** `subtraction`
- **Objective:** Extend the x86-64 CLI calculator (`solve`) to support both addition (`'+'`) and subtraction (`'-'`) across `<a> <op> <b>` command-line arguments, exit with status `1` on invalid argument counts or unsupported operators, format signed results (including negative differences) via `itoa`, write to stdout (`fd = 1`), and exit with status `0`.

---

## 🔬 Low-Level Mechanics & Signed Arithmetic Dispatch

1. **Argument Count & Operator Validation:** Enforces `argc == 4` at `[rsp]` (`argv[0..3]`), loads `argv[2]` (`[rsp + 24]`) into `r14`, and verifies `byte ptr [r14 + 1] == 0` so multi-character strings are rejected before dispatch.
2. **Operand Parsing & Callee-Saved Preservation:** Parses `argv[1]` (`[rsp + 16]`) via `atoi` and stores left operand `a` in `r13` (callee-saved across the second `call atoi` for `argv[3]` at `[rsp + 32]`).
3. **Operator Dispatch & Signed Subtraction:** Branches on `byte ptr [r14]` (`'+'` -> `.do_add`, `'-'` -> `.do_sub`, anything else -> `.error`). Executes `sub r13, rax` (`a - b`), preserving two's-complement negative results (such as `3 - 10 = -7`) for signed `itoa` formatting.
4. **Output & Exit:** Reserves `32` bytes on the stack (`sub rsp, 32`), invokes `itoa(r13, rsp)`, writes `rax` bytes from `rsp` to `fd = 1` via `sys_write` (`rax = 1`), and exits with `sys_exit` (`rax = 60`, `rdi = 0`).

---

## 💻 Source Implementation (`solve.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc == 4 (program_name, <a>, <op>, <b>)
    cmp qword ptr [rsp], 4
    jne .error

    # 2. Verify operator is 1 char long
    mov r14, [rsp + 24]         # argv[2] (<op>)
    cmp byte ptr [r14 + 1], 0   # must be null-terminated after 1 char
    jne .error

    # 3. Convert <a> and <b> to 64-bit integers
    mov rdi, [rsp + 16]         # argv[1] (<a>)
    call atoi
    mov r13, rax                # r13 = a

    mov rdi, [rsp + 32]         # argv[3] (<b>)
    call atoi                   # rax = b

    # 4. Dispatch on '+' or '-'
    cmp byte ptr [r14], '+'
    je .do_add
    cmp byte ptr [r14], '-'
    je .do_sub
    jmp .error

.do_add:
    add r13, rax                # r13 = a + b
    jmp .done

.do_sub:
    sub r13, rax                # r13 = a - b (supports negative differences)

.done:
    sub rsp, 32                 # allocate 32-byte scratch buffer on stack
    mov rdi, r13                # 1st arg to itoa: final result
    mov rsi, rsp                # 2nd arg to itoa: buffer address
    call itoa                   # writes ASCII text to [rsp], returns length in rax

    mov rdx, rax                # sys_write count
    mov rsi, rsp                # sys_write buffer
    mov rdi, 1                  # stdout
    mov rax, 1                  # syscall 1 = sys_write
    syscall

    mov rax, 60                 # syscall 60 = sys_exit
    xor rdi, rdi                # status 0
    syscall

.error:
    mov rdi, 1                  # exit status 1
    mov rax, 60                 # syscall 60 = sys_exit
    syscall
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble object files
as -o atoi.o atoi.s
as -o itoa.o itoa.s
as -o solve.o solve.s

# 2. Link object files into standalone executable
ld -o solve solve.o atoi.o itoa.o

# 3. Run official challenge check against executable
/challenge/check solve
```
