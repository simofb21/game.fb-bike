"""Assemble the public site from an explicit list of distributable files."""
from pathlib import Path
from urllib.parse import urlsplit
from html import escape
import sys
import json
import shutil
import zipfile

site = Path("builds/site")
source = Path("site")
html = (source / "index.html").read_text()
links = json.loads((source / "links.json").read_text())
for name, label in [("online", "Gioca online"), ("android", "Scarica per Android")]:
    url = links[name + "_url"].strip()
    if url:
        parsed = urlsplit(url)
        if parsed.scheme != "https" or not parsed.hostname or parsed.username or parsed.password:
            raise ValueError(f"Indirizzo HTTPS non valido per {name}")
        button = f'<a class="action" href="{escape(url, quote=True)}">{label} ↗</a>'
    else:
        button = f'<button disabled>{label} <small>In preparazione</small></button>'
    html = html.replace("{{" + name + "}}", button)

for system, suffix, signature in [("windows", "exe", b"MZ"), ("linux", "x86_64", b"\x7fELF")]:
    if len(sys.argv)>1 and system != sys.argv[1]:
        continue
    folder = Path("builds") / system
    binary = folder / ("FB-Bike." + suffix)
    pack = folder / "FB-Bike.pck"
    archive = site / f"fb-bike-{system}-x64.zip"
    for path, magic in [(binary, signature), (pack, b"GDPC")]:
        with path.open("rb") as stream:
            if stream.read(len(magic)) != magic:
                raise ValueError(path)
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as out:
        for path in [binary, pack, Path("builds/web/engine-notices.txt")]:
            out.write(path, path.name)
    with zipfile.ZipFile(archive) as out:
        if out.testzip():
            raise ValueError(archive)
    size = f"{archive.stat().st_size / 1e6:.1f} MB".replace(".", ",")
    print(system, size)
    html = html.replace("{{" + system + "}}", size)

if len(sys.argv)>1:
    sys.exit(0)

for path in [source / "style.css", Path("assets/fb-bike.svg"), Path("assets/UbuntuSans.ttf"), Path("assets/UbuntuSans-LICENSE.txt"),
             Path("promo/cover.png"), Path("promo/ride.png"), Path("promo/garage.png")]:
    shutil.copyfile(path, site / path.name)
(site / "index.html").write_text(html)
