# Challenge Documentation: `debugging-programs`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `debugging-programs`
- **Objective:** Launch `/challenge/embryogdb_level1` inside GDB, start execution with `run` (`r`), resume past the program's internal breakpoint (`SIGTRAP` at `main`) using `continue` (`c`), and complete the execution flow.

---

## 🔬 Low-Level Mechanics & GDB Execution Control

1. **GDB Wrapper & `run` (`r`):** Invoking `/challenge/embryogdb_level1` re-executes the challenge binary under GDB. Running `run` (`r`) starts the inferior process from its entry point and displays the introductory prompt.
2. **Breakpoint Trap (`SIGTRAP`) & `continue` (`c`):** The target binary triggers an internal breakpoint trap (`SIGTRAP`), halting execution at `main`. Issuing `continue` (`c`) resumes execution past the trap until normal process exit.

---

## 💻 Session Workflow (`gdb` Commands)

```text
# 1. Launch challenge binary under GDB
/challenge/embryogdb_level1

# 2. Disable debuginfod prompt when prompted
n

# 3. Start program execution inside GDB
run

# 4. Continue past SIGTRAP breakpoint at main until completion
continue
