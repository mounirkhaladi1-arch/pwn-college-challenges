#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into solve.s
echo -n "gszudhjc" > solve.s

# 2. Pipe solve.s bytes into /challenge/runme
cat solve.s | /challenge/runme
