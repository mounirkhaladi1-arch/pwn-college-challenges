#!/usr/bin/env python3
import base64
import sys

correct_password = b"\x03\xf7V\xbfm\xa3\x1a\xb2"
encoded_password = base64.b64encode(correct_password)

sys.stdout.buffer.write(encoded_password)
