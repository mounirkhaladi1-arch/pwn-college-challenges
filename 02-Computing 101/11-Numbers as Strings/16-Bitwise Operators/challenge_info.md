# Challenge Documentation: `bitwise-operators`

## 🛠️ Challenge Overview & Target Track
- **Module:** [numbers-as-strings](https://pwn.college/computing-101/numbers-as-strings/) (`computing-101`)
- **Challenge Name:** `bitwise-operators`
- **Objective:** Extend the x86-64 CLI calculator (`solve`) to support bitwise XOR (`'^'`), bitwise OR (`'|'`), and bitwise AND (`'&'`) alongside addition (`'+'`), subtraction (`'-'`), and multiplication (`'*'`) on `<a> <op> <b>` arguments, reject unsupported or malformed operators with exit code `1`, convert 64-bit results to decimal text via `itoa` into a stack buffer, write to stdout (`fd = 1`), and exit with code `0`.

---

## 🔬 Low-Level Mechanics & Bitwise Operations

1. **Bitwise Dispatch (`xor`, `or`, `and`):** After validating `argc == 4` and single-byte operator termination (`byte ptr [r14 + 1] == 0`), the dispatcher compares `byte ptr [r14]` against `'+'`, `'-'`, `'*'`, `'^'`, `'|'`, and `'&'`, branching to the matching 64-bit operation on `r13` (`a`) and `rax` (`b`).
2. **Bitwise Semantics:**
   - `xor r13, rax` sets each bit to `1` where the corresponding bits of `r13` and `rax` differ.
   - `or r13, rax` sets each bit to `1` where at least one corresponding bit of `r13` or `rax` is `1`.
   - `and r13, rax` sets each bit to `1` only where both corresponding bits of `r13` and `rax` are `1`.
3. **Shell Quoting & Output:** On the command line, `|` and `&` carry shell metacharacter meaning and are quoted (`'|'`, `'&'`), while `*` is quoted to prevent glob expansion. Resulting 64-bit values are formatted via `itoa(r13, rsp)` and written to `fd = 1` via `sys_write` (`rax = 1`).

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

    # 4. Dispatch on arithmetic and bitwise operators
    cmp byte ptr [r14], '+'
    je .do_add
    cmp byte ptr [r14], '-'
    je .do_sub
    cmp byte ptr [r14], '*'
    je .do_imul
    cmp byte ptr [r14], '|'
    je .do_or
    cmp byte ptr [r14], '^'
    je .do_xor
    cmp byte ptr [r14], '&'
    je .do_and
    jmp .error

.do_or:
    or r13, rax                 # r13 = a | b
    jmp .done

.do_xor:
    xor r13, rax                # r13 = a ^ b
    jmp .done

.do_and:
    and r13, rax                # r13 = a & b
    jmp .done

.do_imul:
    imul r13, rax               # r13 = a * b
    jmp .done

.do_add:
    add r13, rax                # r13 = a + b
    jmp .done

.do_sub:
    sub r13, rax                # r13 = a - b

.done:
    # 5. Format result via itoa and write to stdout (fd = 1)
    sub rsp, 32                 # allocate 32-byte scratch buffer on stack
    mov rdi, r13                # 1st arg to itoa: final result
    mov rsi, rsp                # 2nd arg to itoa: buffer address
    call itoa                   # returns byte length in rax

    mov rdx, rax                # sys_write count
    mov rsi, rsp                # sys_write buffer
    mov rdi, 1                  # stdout
    mov rax, 1                  # sys_write
    syscall

    mov rax, 60                 # sys_exit
    xor rdi, rdi                # status 0
    syscall

.error:
    mov rdi, 1                  # exit status 1
    mov rax, 60                 # sys_exit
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
