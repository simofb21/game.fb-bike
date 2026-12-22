"""Integration check for the launcher, using only local HTTP and test processes."""
import subprocess
import sys
from functools import partial
from contextlib import contextmanager
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread
from urllib.request import urlopen


@contextmanager
def running(target):
    process = subprocess.Popen([sys.executable, "tools/serve_web.py", target],
                               stdout=subprocess.PIPE, text=True)
    try:
        yield process
    finally:
        if process.poll() is None:
            process.terminate()
        process.wait(timeout=5)


def verify(port):
    with running("web") as first:
        for line in first.stdout:
            if "Gioco disponibile" in line:
                break
        assert f":{port}/web/" in line and first.poll() is None
        with running("demo") as second:
            output, _ = second.communicate(timeout=5)
            assert second.returncode == 0 and f":{port}/demo/" in output
            assert "già attivo" in output
        for path in ("web", "demo"):
            with urlopen(f"http://127.0.0.1:{port}/{path}/", timeout=3) as response:
                assert b"GODOT_CONFIG" in response.read()
        print(f"OK web + demo on {port}")


verify(8080)
with ThreadingHTTPServer(("127.0.0.1", 8080), partial(SimpleHTTPRequestHandler, directory="builds/web")) as other:
    Thread(target=other.serve_forever, daemon=True).start()
    try:
        verify(8081)
    finally:
        other.shutdown()
