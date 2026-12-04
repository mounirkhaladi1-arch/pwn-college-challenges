# Challenge Documentation: `embryogdb_level4`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `embryogdb_level4`
- **Objective:** Launch `/challenge/embryogdb_level4` inside GDB, intercept the `read` (`syscall 0`) call reading 8 bytes into the stack buffer (`buf`), step out of `__GI___libc_read` to `main` via `finish`, place a breakpoint at the return address in `main` (`break *$rip`), remove transient breakpoints/catchpoints, enable continuous memory display (`display/gx <buf_address>`), and supply each generated 64-bit random stack value across multiple loop iterations until completion.

---

## 🔬 Low-Level Mechanics & Loop Breakpoint / Auto-Display Workflow

1. **Function Exit & Return Address Breakpoint (`finish`, `break *$rip`):** After `catch syscall 0` halts on `read(fd=3, buf=0x7ffd40c27248, nbytes=8)`, running `finish` completes `__GI___libc_read` and returns to `main+558` (`0x64c0911decdf`). Setting `b *$rip` places a breakpoint right after the `read` call inside `main`'s loop so every subsequent iteration halts at the exact same spot.
2. **Automatic Display (`display/gx <address>`):** Registering `display/gx 0x7ffd40c27248` automatically prints the updated 8-byte hex value at the stack buffer on every stop without retyping `x/gx`.
3. **Breakpoint Pruning & Iterative Input:** Deleting catchpoint `2` and breakpoint `3` (`delete 2`, `delete 3`) avoids extra stops inside `libc_read` or `stdin` reads, allowing `continue` (`c`) to cycle cleanly through each generated value until the program exits.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level4

# 2. Disable debuginfod prompt when prompted
n

# 3. Set breakpoint on main, catch read syscall (0), and start execution
b main
catch syscall 0
run

# 4. Continue to the read(fd=3, buf=..., nbytes=8) call, finish to main, and break at $rip
continue
finish
b *$rip

# 5. Remove transient catchpoint/breakpoint, enable auto-display on buf, and loop with continue
delete 2
delete 3
display/gx <buf_address>
continue
```
