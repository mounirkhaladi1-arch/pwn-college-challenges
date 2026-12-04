start
break *main+798 
commands
  silent
  printf "Random value: 0x%llx\n", *(unsigned long long*)($rbp-0x18)
  continue
end
continue
