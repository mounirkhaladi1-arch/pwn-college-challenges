#!/usr/bin/env python3
import requests

r = requests.get("[http://challenge.localhost](http://challenge.localhost)")
print(r.text)
