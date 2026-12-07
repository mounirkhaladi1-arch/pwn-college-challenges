#!/usr/bin/env python3
import sys

a = "bseddhtm"
c = a.encode("utf-16")

sys.stdout.buffer.write(c)
