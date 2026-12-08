#!/usr/bin/env python3
import base64
import sys


def encode_to_bits(s):
    return b"".join(format(c, "08b").encode("latin1") for c in s)


correct_password = b"\xa65\x1f\xfd0\xce\xaf\xf7"
correct_password = base64.b64encode(correct_password)
correct_password = encode_to_bits(correct_password)
correct_password = correct_password.hex().encode("l1")
correct_password = base64.b64encode(correct_password)

sys.stdout.buffer.write(correct_password)
