#!/usr/bin/env python3
import requests

r = requests.get("http://challenge.localhost/challenge", headers={"Host": "pwn.college"})
print(r.text)
