"""AC-3: Finder must match both icon positions to the actual volume entries."""
from pathlib import Path
import sys
from ds_store import DSStore

volume = Path(sys.argv[1])
app, = volume.glob("*.app")
with DSStore.open(str(volume / ".DS_Store"), "r") as store:
    positions = {entry.filename: entry.value for entry in store if entry.code == b"Iloc"}
for name, point in [(app.name, (160, 204)), ("Programme", (560, 204))]:
    if positions.get(name) != point:
        raise SystemExit(f"Finder position mismatch for {name!a}: {positions!a}")
print("OK – Finder icon positions match the volume filenames")
