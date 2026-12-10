#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Send a silent HTTP GET request to /entry with a custom Host header and extract only the flag
curl -sH "Host: sadservers.com" [http://challenge.localhost/entry](http://challenge.localhost/entry) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
