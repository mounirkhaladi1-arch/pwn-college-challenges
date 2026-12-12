#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/run 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/run >/dev/null 2>&1 &)
sleep 1

# Fetch Set-Cookie from the initial response, replay it with curl -b, and extract only the flag
cookie=$(curl -s -i http://127.0.0.1 | grep -oP 'cookie=[^;]+' | head -n1)
curl -s -b "$cookie" http://127.0.0.1 | grep -oP 'pwn\.college\{[^}]+\}'

# Terminate the background server cleanly
pkill -f /challenge/run 2>/dev/null
