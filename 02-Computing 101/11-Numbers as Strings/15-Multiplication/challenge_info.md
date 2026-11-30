# Challenge Documentation: `multiplication`

## 🛠️ Challenge Overview & Target Track
- **Module:** [numbers-as-strings](https://pwn.college/computing-101/numbers-as-strings/) (`computing-101`)
- **Challenge Name:** `multiplication`
- **Objective:** Extend the x86-64 CLI calculator (`solve`) to support multiplication (`'*'`) alongside addition (`'+'`) and subtraction (`'-'`) on `<a> <op> <b>` arguments, reject unsupported or malformed operators with exit code `1`, format signed 64-bit products via `itoa` into a stack scratch buffer, write output to stdout (`fd = 1`), and exit cleanly with code `0`.

---

## 🔬 Low-Level Mechanics & Signed Multiplication (`imul`)

1. **Two-Operand Signed Multiply (`imul r13, rax`):** `imul` computes the signed product of `r13` (`a`) and `rax` (`b`), storing the lower 64 bits back into `r13` and preserving two's-complement sign rules across positive/negative operand combinations (`+ * +`, `+ * -`, `- * -`).
2. **Shell Globbing Awareness:** Passing `*` unquoted on the command line expands to matching filenames in the current working directory; quoting (`"*"` or `'*'`) ensures `argv[2]` arrives as the literal single-byte string `"*"` (`0x2a`, `0x00`).
3. **Dispatch & Formatting Pipeline:** Validates `argc == 4` and single-character operator length (`byte ptr [r14 + 1] == 0`), branches on `'+'`, `'-'`, or `'*'`, converts `r13` via `itoa(r13, rsp)`, writes `rax` bytes to `fd = 1` with `sys_write` (`rax = 1`), and exits via `sys_exit` (`rax = 60`, `rdi = 0`).

---

## 💻 Source Implementation (`solve.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    # 1. Verify argc == 4 (program_name, <a>, <op>, <b>)
    cmp qword ptr [rsp], 4
    jne .error

    # 2. Verify operator is 1 char long and check '+', '-', or '*'
    mov r14, [rsp + 24]         # argv[2] (<op>)
    cmp byte ptr [r14 + 1], 0   # must be null-terminated after 1 char
    jne .error

    # 3. Convert <a> and <b> to 64-bit integers
    mov rdi, [rsp + 16]         # argv[1] (<a>)
    call atoi
    mov r13, rax                # r13 = a

    mov rdi, [rsp + 32]         # argv[3] (<b>)
    call atoi                   # rax = b

    # 4. Dispatch on '+', '-', or '*'
    cmp byte ptr [r14], '+'
    je .do_add
    cmp byte ptr [r14], '-'
    je .do_sub
    cmp byte ptr [r14], '*'
    je .do_imul
    jmp .error

.do_imul:
    imul r13, rax               # r13 = a * b (signed 64-bit product)
    jmp .done

.do_add:
    add r13, rax                # r13 = a + b
    jmp .done

.do_sub:
    sub r13, rax                # r13 = a - b

.done:
    sub rsp, 32                 # allocate scratch buffer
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
    mov rdi, 1
    mov rax, 60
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
