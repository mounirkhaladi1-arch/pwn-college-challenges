# Challenge Documentation: `decoding-practice`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `decoding-practice`
- **Objective:** Convert the 64-bit binary string (`1101000011010001100100111010000010010100101100111111010011011001`) into 8 big-endian bytes and write them to `/challenge/runme`'s `stdin` buffer so `entered_password == decode_from_bits(correct_password)` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Bitstream-to-Bytes Conversion (`decode_from_bits`)

1. **ASCII Bitstring vs. Packed Binary Bytes:** Entering `0b...` or ASCII `'0'`/`'1'` characters sends 64 to 67 text bytes instead of 8 packed bytes (`int(bits, 2).to_bytes(8, "big")`), causing `entered_password == correct_password` to fail.
2. **Big-Endian 8-Byte Packing:** `decode_from_bits()` parses the 64-bit base-2 string (`len % 8 == 0`) into an integer and packs it into `8` bytes in `"big"` byte order (`\xd0\xd1\x93\xa0\x94\xb3\xf4\xd9`). Writing those raw 8 bytes via `sys.stdout.buffer.write(...)` satisfies the comparison cleanly.

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect challenge script
cat /challenge/runme

# 2. Pack 64-bit string into 8 big-endian bytes and pipe to /challenge/runme
python3 -c 'import sys; sys.stdout.buffer.write(int("1101000011010001100100111010000010010100101100111111010011011001", 2).to_bytes(8, "big"))' | /challenge/runme
