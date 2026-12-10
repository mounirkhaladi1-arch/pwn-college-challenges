#!/usr/bin/env python3
import requests

r = requests.get("http://challenge.localhost/validate")
print(r.text)
