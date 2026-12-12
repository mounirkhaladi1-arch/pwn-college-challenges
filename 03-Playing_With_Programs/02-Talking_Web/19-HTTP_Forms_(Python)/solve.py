#!/usr/bin/env python3
import requests

r = requests.post("http://challenge.localhost/trial", data={"auth_key": "ohpwhcfd"})
print(r.text)
