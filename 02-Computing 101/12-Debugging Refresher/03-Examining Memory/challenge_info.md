# Challenge Documentation: `examining-memory`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `examining-memory`
- **Objective:** Launch `/challenge/embryogdb_level3` inside GDB, intercept `read` (`syscall 0`) reading 8 bytes from `fd=3` into a stack buffer (`buf`), examine the populated stack address after `read` returns using `x/gx <buf>`, remove the syscall catchpoint so `stdin` prompts proceed cleanly, and submit the 64-bit hex value.

---

## 🔬 Low-Level Mechanics & Memory Examination in GDB

1. **Syscall Catchpoint & Buffer Address (`catch syscall 0`):** Setting `catch syscall 0` pauses on `read` calls and returns. The call with `fd=3, buf=0x7ffc5406c348, nbytes=8` targets the stack buffer holding the random value (`0x0000000000000000` before `read` completes).
2. **Examining Stack Memory (`x/gx <address>`):** After `read` returns, `x/gx 0x7ffc5406c348` reads one 8-byte (`g`, giant word) value in hexadecimal (`x`) from that stack address (`0xdc7f0833c4e38bb5`).
3. **Catchpoint Cleanup & `continue` (`delete <id>`, `c`):** Deleting the `read` catchpoint (`delete 2`) prevents stopping on subsequent `stdin` reads (`fd=0`), allowing `continue` (`c`) to reach the prompt and accept the extracted hex value.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level3

# 2. Disable debuginfod prompt when prompted
n

# 3. Set breakpoint on main, catch read syscall (0), and start execution
b main
catch syscall 0
run

# 4. Continue to the read(fd=3, buf=..., nbytes=8) call and return
continue
continue

# 5. Examine 8-byte hex value written to the stack buffer
x/gx <buf_address>

# 6. Remove catchpoint, continue to prompt, and enter the hex value
delete 2
continue
```
