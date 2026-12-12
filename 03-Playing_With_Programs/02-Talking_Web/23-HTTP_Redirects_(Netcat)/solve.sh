#!/bin/bash

# Clean up any leftover server processes occupying port 80
pkill -f /challenge/server 2>/dev/null

# Start the challenge server silently inside a subshell so Bash prints no job termination notice
(/challenge/server >/dev/null 2>&1 &)
sleep 1

# Request / via nc, parse the Location header target without trailing CR, and follow it
path=$(printf "GET / HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" | nc challenge.localhost 80 | grep -iPo '^Location:\s*\K\S+' | tr -d '\r')
printf "GET %s HTTP/1.1\r\nHost: challenge.localhost\r\nConnection: close\r\n\r\n" "$path" | nc challenge.localhost 80 | grep -o 'pwn\.college{[^}]*}'

# Terminate the background server cleanly
pkill -f /challenge/server 2>/dev/null
