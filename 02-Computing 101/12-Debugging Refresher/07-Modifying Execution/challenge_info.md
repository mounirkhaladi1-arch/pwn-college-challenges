# Challenge Documentation: `modifying-execution`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `modifying-execution`
- **Objective:** Launch `/challenge/embryogdb_level7` in GDB, start the inferior process with `run` (`r`) so an active debuggable process exists, and immediately invoke `win()` via `call (void)win()` without manual breakpoints, `continue`, or GDB scripts.

---

## 🔬 Low-Level Mechanics & Minimal `r` -> `call` Execution

1. **Active Process Requirement:** Calling `call (void)win()` before starting the inferior fails with `"You can't do that without a process to debug."` Issuing `r` (`run`) spawns the process and pauses at its initial trap so function calls can be evaluated directly.
2. **Direct `win()` Invocation:** Executing `call (void)win()` directly inside the running inferior invokes `win()` immediately, bypassing loop checks or intermediate breakpoints.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level7

# 2. Start the process and invoke win() directly
r
call (void)win()
```
