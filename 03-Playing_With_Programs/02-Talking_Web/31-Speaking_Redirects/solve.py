#!/usr/bin/env python3
import os
import re
import socket
import subprocess
import threading
import time
import flask

app = flask.Flask(__name__)
app.secret_key = os.urandom(8)


@app.route("/", methods=["GET"])
def challenge():
    if "Firefox" not in flask.request.headers.get("User-Agent", ""):
        flask.abort(400, "You are using an incorrect client to access this resource!")

    query = f"?{flask.request.query_string.decode()}" if flask.request.query_string else ""
    return flask.redirect(f"[http://challenge.localhost:80/complete](http://challenge.localhost:80/complete){query}", code=302)


def wait_for_port(host: str, port: int, timeout: float = 3.0) -> None:
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with socket.create_connection((host, port), timeout=0.2):
                return
        except OSError:
            time.sleep(0.05)
    raise RuntimeError(f"Timed out waiting for {host}:{port}")


def main() -> None:
    server_proc = subprocess.Popen(
        ["/challenge/server"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    try:
        wait_for_port("127.0.0.1", 80)

        flask_thread = threading.Thread(
            target=lambda: app.run("challenge.localhost", 1337, use_reloader=False),
            daemon=True,
        )
        flask_thread.start()
        wait_for_port("127.0.0.1", 1337)

        res = subprocess.run(["/challenge/client"], capture_output=True, text=True, check=True)
        match = re.search(r"pwn\.college\{[^}]+\}", res.stdout)
        if match:
            print(match.group(0))
    finally:
        server_proc.terminate()
        server_proc.wait()


if __name__ == "__main__":
    main()
