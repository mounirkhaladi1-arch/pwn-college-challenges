# Challenge Documentation: `decoding-hex`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `decoding-hex`
- **Objective:** Send the raw 8 decoded bytes of `83a3c7dddbeeebc2` (`\x83\xa3\xc7\xdd\xdb\xee\xeb\xc2` in stream order, not reversed) via `stdin` to `/challenge/runme` so `entered_password == correct_password` (`bytes.fromhex(b"83a3c7dddbeeebc2".decode("l1"))`) without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Byte-Stream vs. Integer/Endianness Traps

1. **Decoding `correct_password` to Raw Bytes (`bytes.fromhex()`):** Unlike `more-hex` where user input is hex-decoded, `/challenge/runme` decodes `b"83a3c7dddbeeebc2"` via `bytes.fromhex(...)` into raw binary bytes (`83 a3 c7 dd db ee eb c2`) and compares `sys.stdin.buffer.read1()` directly against those 8 raw bytes.
2. **Decimal String & Byte-Reversal Pitfalls:** Converting `0x83a3c7dddbeeebc2` to a base-10 string (`9485644995863964610`) sends ASCII digits rather than raw bytes, and reversing byte pairs with `tac` reorders the byte stream (`c2 eb ee db dd c7 a3 83`) and fails equality. Keeping forward byte pair order (`fold -w2 | sed 's/^/\\x/' | tr -d '\n'`) emits the exact 8 bytes in stream order.

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect challenge script
cat /challenge/runme

# 2. Emit decoded 8 bytes in forward stream order and pipe to /challenge/runme
echo -e -n "$(echo "83a3c7dddbeeebc2" | fold -w2 | sed 's/^/\\x/' | tr -d '\n')" | /challenge/runme
