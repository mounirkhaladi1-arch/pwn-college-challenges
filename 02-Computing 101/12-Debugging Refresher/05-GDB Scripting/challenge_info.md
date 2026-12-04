# Challenge Documentation: `gdb-scripting`

## 🛠️ Challenge Overview & Target Track
- **Module:** `debugging-refresher`
- **Challenge Name:** `gdb-scripting`
- **Objective:** Automate collecting repeated random 64-bit values in `/challenge/embryogdb_level5` using a GDB command script (`solve.gdb`) sourced via `source solve.gdb` after launching the challenge wrapper, printing each value automatically on breakpoint hit and continuing execution across all loop rounds.

---

## 🔬 Low-Level Mechanics & GDB Script Automation (`solve.gdb`)

1. **Symbol Availability & Wrapper Handoff:** Running `/challenge/embryogdb_level5` starts an outer GDB process that re-executes the target binary under `/usr/bin/gdb`. Symbols like `main` only resolve once the target image is loaded into the active inferior, so sourcing `solve.gdb` inside the active session (`source solve.gdb`) avoids premature symbol errors on outer processes.
2. **Automated Breakpoint `commands` & `continue`:** Attaching a `commands` block (with `silent`, memory/variable inspection, and `continue`) to a breakpoint at the post-read address in `main` prints each random 64-bit value automatically on every iteration and resumes execution so all rounds can be answered without manual inspection commands.

---

## 💻 Session Workflow (`solve.gdb` & `gdb` Commands)

```text
start
break *main+798 
commands
  silent
  printf "Random value: 0x%llx\n", *(unsigned long long*)($rbp-0x18)
  continue
end
continue

```

```text
# 2. Launch challenge binary, then source solve.gdb inside GDB
/challenge/embryogdb_level5
source solve.gdb
c
```
