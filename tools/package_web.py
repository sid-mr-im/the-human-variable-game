"""Keep the previous release outside Hosting and publish one consistent static bundle locally."""
from pathlib import Path
import hashlib
import sys
import time

stage = Path(sys.argv[1])
entry = stage / "index.html"
payload = ["index." + suffix for suffix in
           ("js", "pck", "wasm", "audio.worklet.js", "audio.position.worklet.js")]
digest = hashlib.sha256()
for name in payload:
    file = stage / name
    if not file.stat().st_size:
        raise SystemExit(f"Empty export {name}")
    digest.update(hashlib.sha256(file.read_bytes()).digest())
cover = Path("web/director.jpg")
theme = Path("audio/score.mp3")
digest.update(hashlib.sha256(theme.read_bytes()).digest())
digest.update(hashlib.sha256(cover.read_bytes()).digest())
version = "v-" + digest.hexdigest()[:20]
target = Path("builds/preview")
release = stage / "release"
bundle = release / version
bundle.mkdir(parents=True)
(bundle / cover.name).write_bytes(cover.read_bytes())
(bundle / "theme.mp3").write_bytes(theme.read_bytes())
for name in payload:
    (stage / name).rename(bundle / name)
(stage / "notices.txt").rename(release / "notices.txt")
html = entry.read_text()
if "<head>" not in html or "$GODOT_" in html:
    raise SystemExit("Unexpected Godot shell")
(release / "index.html").write_text(html.replace("<head>", f'<head><base href="./{version}/">', 1))
backup = target.with_name(f"web-backup-{time.time_ns()}")
if target.exists():
    target.rename(backup)
try:
    release.rename(target)
except OSError:
    if backup.exists():
        backup.rename(target)
    raise
print("Built", version, "in", target)
