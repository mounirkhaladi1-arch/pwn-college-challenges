#!/usr/bin/env python3
import sys

a = b"!\xc9L!1H\x8a\xf7"
a = a.hex()
a = a[::-1]
d = a.encode("l1")

sys.stdout.buffer.write(d)
