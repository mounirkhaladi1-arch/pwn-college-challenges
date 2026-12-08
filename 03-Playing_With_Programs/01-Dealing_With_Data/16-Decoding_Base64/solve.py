#!/usr/bin/env python3
import base64
import sys

correct_password = b"XH16gGsHceo="
decoded_password = base64.b64decode(correct_password.decode("l1"))

sys.stdout.buffer.write(decoded_password)
