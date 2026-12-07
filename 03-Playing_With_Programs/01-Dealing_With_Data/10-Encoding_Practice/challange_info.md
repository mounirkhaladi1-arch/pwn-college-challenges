# Challenge Documentation: `encoding-practice`

## 🛠️ Challenge Overview & Target Track
- **Module:** `data-dealings`
- **Challenge Name:** `encoding-practice`
- **Objective:** Encode the 8 target bytes (`b"\xbe\xaa\xba\x88\xa9\x89\xcb\x90"`) as a 64-character ASCII binary string (`1011111010101010101110101000100010101001100010011100101110010000`) without a trailing newline and pipe it to `/challenge/runme` so `decode_from_bits(entered_password) == correct_password` without embedding full flag strings in repository logs.

---

## 🔬 Low-Level Mechanics & Byte-to-Bitstring Encoding (`decode_from_bits`)

1. **Encoding Raw Bytes into a Bitstream (`bin(0xbeaaba88a989cb90)`):** Unlike `decoding-practice` where input is packed bytes, `encoding-practice` calls `decode_from_bits(entered_password)` on user input—requiring an ASCII string composed solely of `'0'` and `'1'` characters (`len % 8 == 0`, here `64` bytes/bits) rather than raw packed bytes or a `0b` prefix.
2. **Avoiding Non-String `int(x, 2)` Errors:** `int(0xbeaaba88a989cb90, 2)` raises `TypeError` because `int(..., base)` requires a string/bytes literal, whereas `0xbeaaba88a989cb90` is already an integer whose `bin(...)` representation yields the 64 bits (`10111110...10010000`). Piping with `echo -n` avoids a trailing `\n` (`0x0a`), which would fail the `set(s) <= {"0", "1"}` assertion.

---

## 💻 Execution & Input Workflow

```bash
# 1. Inspect challenge script
cat /challenge/runme

# 2. Pipe 64-bit ASCII bitstream without trailing newline to /challenge/runme
echo -n '1011111010101010101110101000100010101001100010011100101110010000' | /challenge/runme
