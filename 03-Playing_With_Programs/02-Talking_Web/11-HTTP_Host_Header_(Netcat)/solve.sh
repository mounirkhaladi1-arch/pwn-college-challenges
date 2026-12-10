#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# pass the path and the host found on cat /challenge/server to nc and extract the flag pwn.college{...} 
printf "GET /submit HTTP/1.1\r\nHost: cryptohack.org\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
