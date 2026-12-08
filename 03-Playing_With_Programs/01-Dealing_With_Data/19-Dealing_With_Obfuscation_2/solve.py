#!/usr/bin/env python3
import base64
import sys

# 1. Compute target correct_password bytes
correct_password = b"\x91\xb45R)\x1b\x83F"
correct_password = correct_password[::-1]
correct_password = correct_password[::-1]
correct_password = correct_password.hex().encode("l1")
correct_password = base64.b64encode(correct_password)

# 2. Invert entered_password transformations in reverse order
payload = correct_password.hex().encode("l1")
payload = payload[::-1]

# 3. Write exact 48-byte payload to stdout buffer
sys.stdout.buffer.write(payload)
