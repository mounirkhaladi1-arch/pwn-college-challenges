#!/usr/bin/env python3
import requests

s = requests.Session()
s.get("http://127.0.0.1")
r = s.get("http://127.0.0.1")
print(r.text)
