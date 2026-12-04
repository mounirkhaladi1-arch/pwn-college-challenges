# Challenge Documentation: setting breakpoints

## 🛠️ Challenge Overview & Target Track
- **Module:** debugging-refresher
- **Challenge Name:** embryogdb_level4
- **Objective:** Launch `/challenge/embryogdb_level4` inside GDB, break at `main` to bypass dynamic linker `read` calls, intercept the `read` (syscall 0) call reading 8 bytes from `/dev/urandom` into the stack buffer (`buf`), step out of `__GI___libc_read` back to `main` via `finish`, place a breakpoint at the return address in `main` (`b *$rip`), remove the transient syscall catchpoint (`delete 2`), enable continuous memory display (`display/gx <buf_address>`), and supply each generated 64-bit random stack value across multiple loop iterations until completion.

## 🔬 Low-Level Mechanics & Loop Breakpoint / Auto-Display Workflow
- **Dynamic Linker Filtering (`b main` before `catch syscall 0`):** Setting `catch syscall 0` after `main` is reached skips initial `ld.so` `read` syscalls (such as loading `libc.so.6`'s 832-byte ELF header) so the catchpoint triggers directly on `read(fd=3, buf=0x7ffd40c27248, nbytes=8)`.
- **Function Exit & Return Address Breakpoint (`finish`, `b *$rip`):** After `catch syscall 0` halts on `read` entry, the first `finish` completes the syscall return inside `__GI___libc_read` and the second `finish` returns to `main+558` (`0x64c0911decdf`). Setting `b *$rip` places a breakpoint right after the `read` call inside `main`'s loop so every subsequent iteration halts at the exact same spot.
- **Automatic Display (`display/gx <address>`):** Registering `display/gx <buf_address>` automatically prints the updated 8-byte hex value at the stack buffer on every stop without retyping `x/gx`.
- **Catchpoint Pruning & Iterative Input:** Deleting Catchpoint 2 (`delete 2`) prevents extra stops on `stdin` byte reads (`fd=0`), allowing `continue` (`c`) to cycle cleanly through each generated value until the program exits.

## 💻 Session Workflow (gdb Commands)
```gdb
# 1. Start at main first (skips all libc startup reads!)
b main
run

# 2. Now catch the /dev/urandom read inside main
catch syscall 0
continue

# 3. Continue past the built-in SIGTRAP banner to reach read(fd=3, buf=0x7fff..., nbytes=8)
continue

# 4. Copy the buf=0x7fff... address shown on screen, finish __GI___libc_read, and finish back to main
finish
finish

# 5. Lock in a permanent breakpoint in main and auto-display that buf address
b *\$rip
delete 2
display/gx <buf_address>
continue
```
