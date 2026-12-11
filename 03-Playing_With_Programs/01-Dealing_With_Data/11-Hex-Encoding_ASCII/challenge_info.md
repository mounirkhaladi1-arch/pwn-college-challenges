# Challenge Documentation: `hex-encoding-ascii`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `hex-encoding-ascii`
- **Objective:** Encode the 8 ASCII characters of `b"qpfzebsy"` into their 16-character hexadecimal representation (`7170667a65627379`) without leading spaces or trailing newlines and pipe it to `/challenge/runme` so `bytes.fromhex(entered_password.decode("l1"))` equals `b"qpfzebsy"`, without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & ASCII-to-Hex Encoding (`bytes.fromhex`)

1. **Hex-Decoding User Input into ASCII Bytes:** `/challenge/runme` reads raw input via `sys.stdin.buffer.read1()`, decodes it with `"l1"` (`latin-1`), and applies `bytes.fromhex(...)`, comparing the decoded byte sequence directly against the 8 ASCII bytes `b"qpfzebsy"` (`71 70 66 7a 65 62 73 79`).
2. **Leading Whitespace Trap:** Including a leading space (`" qpfzebsy"` -> `207170667a65627379`, 18 hex chars / 9 bytes) introduces `0x20` (`' '`) at the start of the decoded bytes and fails equality with `b"qpfzebsy"`. Sending the exact 16 hex characters (`7170667a65627379`) via `echo -n` produces the exact 8 expected bytes.

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect challenge script
cat /challenge/runme

# 2. Pipe 16-character hex encoding of "qpfzebsy" without trailing newline to /challenge/runme
echo -n "7170667a65627379" | /challenge/runme
```
