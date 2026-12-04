# Challenge Documentation: gdb-scripting

## 🛠️ Challenge Overview & Target Track
- **Module:** debugging-refresher
- **Challenge Name:** gdb-scripting
- **Objective:** Automate collecting repeated random 64-bit values in `/challenge/embryogdb_level5` using a GDB command script (`solve.gdb`) sourced via `source solve.gdb` inside the SUID-privileged GDB session launched by `/challenge/embryogdb_level5`, printing each value automatically on breakpoint hit and continuing execution across all loop rounds.

## 🔬 Low-Level Mechanics & GDB Script Automation (`solve.gdb`)
- **SUID Wrapper Handoff (`/challenge/embryogdb_level5`):** Running `/challenge/embryogdb_level5` directly preserves its SUID-root privileges (`euid=0`) while spawning `/usr/bin/gdb` on the target binary. Sourcing `solve.gdb` (`source solve.gdb`) inside that active session keeps root privileges intact (unlike launching `/usr/bin/gdb` manually) and ensures `main` symbols are already resolved.
- **Automated Breakpoint `commands` & `continue` (`*main+798`, `$rbp-0x18`):** Attaching a `commands` block (using `silent`, `printf "Random value: 0x%llx\n", *(unsigned long long*)($rbp-0x18)`, and `continue`) to `*main+798`—the instruction immediately following `call <read@plt>`—reads and prints each 8-byte random value automatically on every loop iteration without manual inspection.
- **Initial Banner Trap (`SIGTRAP`):** The binary executes a built-in breakpoint (`SIGTRAP`) right after printing its welcome banner, pausing the script's initial `continue`; issuing `c` once resumes execution into the loop so all 8 rounds run automatically.

## 💻 Session Workflow (`solve.gdb` & GDB Commands)

### `solve.gdb`
```gdb
start
break *main+798
commands
  silent
  printf "Random value: 0x%llx\n", *(unsigned long long*)(\$rbp-0x18)
  continue
end
continue
```

### Terminal & GDB Execution
```bash
# 1. Launch the SUID challenge binary directly to enter its privileged GDB session
/challenge/embryogdb_level5

# 2. Load the script, resume past the initial banner SIGTRAP, and paste each printed value
source solve.gdb
c
```
