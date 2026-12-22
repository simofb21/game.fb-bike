"""Serve local Godot exports. Never advertise a URL until bind succeeds."""
import argparse
import errno
import threading
import tempfile
import secrets
from http.client import HTTPConnection, HTTPException
import webbrowser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("target", choices=["web", "demo"], default="web", nargs="?")
parser.add_argument("--open", action="store_true")
args = parser.parse_args()
target = args.target
if not Path("builds", target, "index.html").is_file():
    parser.error(f"Build {target} assente. Esegui ./build.sh" +
                 (" --dev-demo" if target == "demo" else ""))


class GameHandler(SimpleHTTPRequestHandler):
    def __init__(self, *params):
        super().__init__(*params, directory="builds")

    def send_head(self):
        if self.path.split("?", 1)[0] == "/":
            self.send_response(302)
            self.send_header("Location", f"/{target}/")
            self.end_headers()
            return None
        return super().send_head()

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


def serves_this_build(port):
    # A short-lived file outside the exports also identifies older servers
    # serving this exact checkout, without relying on a port or process name.
    connection = HTTPConnection("127.0.0.1", port, timeout=0.5)
    try:
        with tempfile.NamedTemporaryFile(dir="builds", prefix="fb-check-") as probe:
            marker = secrets.token_bytes(16)
            probe.write(marker)
            probe.flush()
            connection.request("GET", "/" + Path(probe.name).name)
            response = connection.getresponse()
            return response.status == 200 and response.getheader("Content-Length") == "16" and response.read(16) == marker
    except (OSError, HTTPException):
        return False
    finally:
        connection.close()


def launch():
    for port in range(8080, 8100):
        url = f"http://127.0.0.1:{port}/{target}/"
        try:
            server = ThreadingHTTPServer(("127.0.0.1", port), GameHandler)
        except OSError as exc:
            if exc.errno != errno.EADDRINUSE:
                parser.exit(1, f"Avvio del server locale non riuscito ({exc}).\n")
            if not serves_this_build(port):
                print(f"Porta {port} occupata, provo la successiva.", flush=True)
                continue
            print(f"Server FB-BIKE già attivo. Apri {url}", flush=True)
            if args.open:
                webbrowser.open(url)
            return

        with server:
            print(f"Gioco disponibile su {url} (Ctrl+C per fermare il server)", flush=True)
            if args.open:
                threading.Thread(target=webbrowser.open, args=(url,), daemon=True).start()
            try:
                server.serve_forever()
            except KeyboardInterrupt:
                pass
            return
    parser.exit(1, "Nessuna porta disponibile tra 8080 e 8099.\n")


launch()
