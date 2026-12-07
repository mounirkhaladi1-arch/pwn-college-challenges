#!/bin/bash

# 1. Write exact 8-byte password without trailing newline into okeu
echo -n "cuoqckbp" > okeu

# 2. Pass filename okeu as sys.argv[1] to /challenge/runme
/challenge/runme okeu
