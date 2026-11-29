# Challenge Documentation: `sum-them-all`

## 🛠️ Challenge Overview & Target Track
- **Module:** [numbers-as-strings](https://pwn.college/computing-101/numbers-as-strings/) (`computing-101`)
- **Challenge Name:** `sum-them-all`
- **Objective:** Build a standalone x86-64 executable (`solve`) that reads signed integer arguments from `argv[1..argc-1]`, converts each string via `atoi`, accumulates a signed total, converts the total back to ASCII via `itoa` into a stack scratch buffer, writes the resulting bytes to stdout (`fd = 1`) via `sys_write` (`rax = 1`), and exits cleanly via `sys_exit` (`rax = 60`).

---

## 🔬 Low-Level Mechanics & Multi-Object Linking

1. **Stack Entry Layout & Callee-Saved State:** At `_start`, `[rsp]` holds `argc` and `[rsp + 16]` points to `argv[1]`. Using callee-saved registers (`rbx`, `r12`, `r13`) preserves the `argv` cursor, remaining argument count (`argc - 1`), and running sum across `call atoi` invocations per System V AMD64 ABI rules.
2. **Loop & Dereference Mechanics:** Each iteration checks if remaining arguments equal `0`, dereferences `[rbx]` to pass `char*` in `rdi` to `atoi`, adds the signed `rax` return value to `r13`, advances `rbx` by `8` bytes (`sizeof(char*)`), and decrements `r12`. When `argc == 1` (no number arguments), `r12` is `0`, `r13` is `0`, and `itoa(0, buf)` outputs `b'0'`.
3. **Stack Scratch Buffer & `sys_write`:** Subtracts `32` bytes from `rsp` to allocate a scratch buffer, passes the total in `rdi` and `rsp` (address, not dereferenced) in `rsi` to `itoa`, receives byte length in `rax`, and issues `sys_write` (`rax = 1`, `rdi = 1`, `rsi = rsp`, `rdx = rax`) followed by `sys_exit` (`rax = 60`, `rdi = 0`).
4. **Multi-Object Linking:** Linking `solve.o`, `atoi.o`, and `itoa.o` together (`ld -o solve solve.o atoi.o itoa.o`) resolves external `.global` symbols (`atoi` and `itoa`) across translation units without needing `-shared`.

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

.arg_loop:
    cmp r12, 0
    je .done
    mov rdi, [rbx]          # dereference argv[i] string pointer
    call atoi               # convert string to integer in rax
    add r13, rax            # add to running total
    add rbx, 8              # move to next argv pointer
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
```

---

## 🚀 Build, Link & Validation Workflow

```bash
# 1. Assemble all object files
as -o atoi.o atoi.s
as -o itoa.o itoa.s
as -o solve.o solve.s

# 2. Link object files into a standalone executable
ld -o solve solve.o atoi.o itoa.o

# 3. Run official challenge check against the executable
/challenge/check solve
```
 Note: **don't name the loops in the same way across the files or the assembler will give you an error!!**
