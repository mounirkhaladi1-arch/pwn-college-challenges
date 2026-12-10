#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Send a GET request to /evaluate with URL-encoded query parameters via curl and extract only the flag
curl -s -G --data-urlencode "verify=kxqhhioe" --data-urlencode "auth_pass=azymkygt" --data-urlencode "secret=bqgqpqox" [http://challenge.localhost/evaluate](http://challenge.localhost/evaluate) | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
