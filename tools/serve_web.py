"""Serve local Godot exports. Never advertise a URL until bind succeeds."""
import argparse
import errno
import threading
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


try:
    server = ThreadingHTTPServer(("127.0.0.1", 8080), GameHandler)
except OSError as exc:
    if exc.errno == errno.EADDRINUSE:
        parser.exit(1, "Porta 8080 occupata. Ferma il server precedente con Ctrl+C e riprova.\n")
    parser.exit(1, f"Avvio del server locale non riuscito ({exc}).\n")

with server:
    url = f"http://127.0.0.1:8080/{target}/"
    print(f"Gioco disponibile su {url} (Ctrl+C per fermare il server)", flush=True)
    if args.open:
        threading.Thread(target=webbrowser.open, args=(url,), daemon=True).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
