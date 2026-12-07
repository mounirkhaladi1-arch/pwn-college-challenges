#!/bin/bash

# 1. Inspect challenge script
cat /challenge/runme

# 2. Supply raw hex string (without 0x prefix) on stdin
echo -n "8adbccdeeb9db19a" | /challenge/runme
