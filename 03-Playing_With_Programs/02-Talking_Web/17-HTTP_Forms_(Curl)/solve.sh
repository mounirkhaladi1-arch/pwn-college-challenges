#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Send a POST request with form parameter pass=wrxfcbng via curl and extract only the flag
curl -s -d "pass=wrxfcbng" [http://challenge.localhost/challenge](http://challenge.localhost/challenge) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
