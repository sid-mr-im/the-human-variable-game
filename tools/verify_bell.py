"""Guard a local build and optionally compare the served Firebase bytes."""
from pathlib import Path
import hashlib
import json
import re
import sys
import urllib.request

root = Path(__file__).resolve().parents[1]
target = "thv-second-bell"
default = "the-human-variable"
config = json.loads((root / "firebase.bell.json").read_text())
hosting = config["hosting"]
if set(config) != {"hosting"} or hosting.get("site") != target or "target" in hosting:
    sys.exit("Refusing a different site or project configuration")
if set(hosting) != {"site", "public", "ignore", "headers"} or hosting["public"] != "builds/preview":
    sys.exit("Unexpected Hosting configuration")
release = root / hosting["public"]
if release.is_symlink() or release.resolve() != root / "builds/preview":
    sys.exit("Invalid release directory")
html = (release / "index.html").read_text()
version = re.search(r'<base href="./(v-[0-9a-f]{20})/">', html)
if not version or "bellMode" not in html:
    sys.exit("Missing Director's Cut package")
version = version.group(1)
wanted = {"index.html", "notices.txt"}
for name in ["index.js","index.wasm","index.pck","index.audio.worklet.js","index.audio.position.worklet.js","director.jpg","theme.mp3"]:
    wanted.add(version + "/" + name)
files = list(release.rglob("*"))
if any(f.is_symlink() for f in files) or {f.relative_to(release).as_posix() for f in files if f.is_file()} != wanted:
    sys.exit("Unexpected public payload")

def fetch(site, name):
    url = f"https://{site}.web.app/{name}"
    with urllib.request.urlopen(url, timeout=100) as r:
        if r.geturl() != url or r.status != 200:
            raise ValueError(url)
        return r.read()

if "--remote" in sys.argv or "--frozen" in sys.argv:
    if b"v-558453594863b56f5ac4" not in fetch(default, ""):
        sys.exit("Submitted bundle has changed")
    print("Competition bundle unchanged")
for name in sorted(wanted):
    data = (release / name).read_bytes()
    if not data:
        sys.exit("Empty payload " + name)
    if "--remote" in sys.argv and data != fetch(target, "" if name == "index.html" else name):
        sys.exit("Mismatch " + name)
    print(hashlib.sha256(data).hexdigest()[:16], name)
print("Verified",target,version,"remote" if "--remote" in sys.argv else "local")

