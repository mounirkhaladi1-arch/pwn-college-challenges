# Challenge Documentation: `addition`

## 🛠️ Challenge Overview & Target Track
- **Module:** [numbers-as-strings](https://pwn.college/computing-101/numbers-as-strings/) (`computing-101`)
- **Challenge Name:** `addition`
- **Objective:** Implement a standalone x86-64 calculator executable (`solve`) that parses `argv[1]` (left operand), `argv[2]` (operator string), and `argv[3]` (right operand), validates that `argv[2]` is strictly the single-character `'+'` (`0x2b` followed by null byte `0x00`), converts both operands via `atoi`, computes their sum, formats the result via `itoa` into a stack buffer, writes the ASCII output to stdout (`fd = 1`), and exits with code `0` (or exits with code `1` on unsupported/malformed operators).

---

## 🔬 Low-Level Mechanics & Operator Validation

1. **Stack `argv` Layout:** On entry at `_start`, `[rsp]` holds `argc`, `[rsp + 8]` holds `argv[0]`, `[rsp + 16]` holds `argv[1]` (`<a>`), `[rsp + 24]` holds `argv[2]` (`<op>`), and `[rsp + 32]` holds `argv[3]` (`<b>`).
2. **Strict Single-Character Operator Check:** Loading `r14` with `[rsp + 24]` gives the `char*` pointer to `argv[2]`. Dereferencing `byte ptr [r14]` checks for `'+'` (`0x2b`), and checking `byte ptr [r14 + 1] == 0` ensures no trailing characters exist (such as `"+?"`). Any mismatch branches to `.error` and invokes `sys_exit(1)`.
3. **Operand Conversion & Accumulation:** Each operand pointer is passed in `rdi` to `atoi`, with non-volatile registers (`r12`, `r13`, `rbx`) preserving loop/operand state across calls.
4. **Output Formatting & `sys_write`:** Reserves scratch space on the stack (`sub rsp, 32`), invokes `itoa(sum, rsp)` to write ASCII digits and return byte length in `rax`, writes `rax` bytes from `rsp` to `fd = 1` via `sys_write` (`rax = 1`), and exits cleanly via `sys_exit` (`rax = 60`, `rdi = 0`).

---

## 💻 Source Implementation (`solve.s`)

```assembly
.intel_syntax noprefix
.global _start

_start:
    mov r12, [rsp]          # r12 = argc
    dec r12                 # r12 = argc - 1 (number of args to sum)
    lea rbx, [rsp + 16]     # rbx = pointer to argv[1]
    xor r13, r13            # r13 = 0 (running total)
    mov r14, [rsp + 24]     # r14 = pointer to argv[2] (operator string)

.arg_loop:
    cmp r12, 0
    je .done
    cmp byte ptr [r14], 0x2b
    jne .error
    cmp byte ptr [r14 + 1], 0
    jne .error
    mov rdi, [rbx]          # dereference argv[i] string pointer
    call atoi               # convert string to integer in rax
    add r13, rax            # add to running total
    add rbx, 8              # advance to next argv pointer
    dec r12                 # decrement remaining count
    jmp .arg_loop

.done:
    sub rsp, 32             # allocate 32-byte scratch buffer on the stack
    mov rdi, r13            # 1st arg to itoa: final sum
    mov rsi, rsp            # 2nd arg to itoa: buffer address
    call itoa               # writes text to [rsp], returns byte length in rax

    mov rdx, rax            # sys_write count = byte length returned by itoa
    mov rsi, rsp            # sys_write buffer = stack scratchpad
    mov rdi, 1              # sys_write fd = 1 (stdout)
    mov rax, 1              # syscall 1 = sys_write
    syscall

    mov rax, 60             # syscall 60 = sys_exit
    xor rdi, rdi            # exit status = 0
    syscall

.error:
    mov rdi, 1              # exit status = 1 (unsupported operator)
    mov rax, 60             # syscall 60 = sys_exit
    syscall
