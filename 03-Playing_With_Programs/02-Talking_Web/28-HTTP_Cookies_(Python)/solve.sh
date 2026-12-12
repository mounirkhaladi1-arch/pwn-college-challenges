#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/run 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/run >/dev/null 2>&1 &)
sleep 1

# Run the Python request script and extract only the flag
python3 solve.py | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/run 2>/dev/null
