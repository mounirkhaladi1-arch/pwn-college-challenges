# 1. Start at main first (skips all libc startup reads!)
b main
run

# 2. Now catch the /dev/urandom read inside main
catch syscall 0
continue

# 3. Continue past the built-in SIGTRAP banner to reach read(fd=3, buf=0x7fff..., nbytes=8)
continue

# 4. Copy the buf=0x7fff... address shown on screen, finish __GI___libc_read, and finish back to main
finish
finish

# 5. Lock in a permanent breakpoint in main and auto-display that buf address
b *\$rip
delete 2
display/gx <buf_address>
continue
