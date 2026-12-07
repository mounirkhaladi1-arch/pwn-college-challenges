#!/bin/bash

# Extract the hardcoded password bytes from /challenge/runme and pipe to stdin
grep -oP 'correct_password = b"\K[^"]+' /challenge/runme | /challenge/runme
