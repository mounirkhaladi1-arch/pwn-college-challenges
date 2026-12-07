#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into okeu
echo -n "mmbeqcvt" > okeu

# 2. Run the challenge check
cat okeu | /challenge/runme
