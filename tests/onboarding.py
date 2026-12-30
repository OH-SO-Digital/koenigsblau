"""AC-1: Keep the primary action between opening and signing instructions."""
from pathlib import Path

src = Path(__file__).resolve().parents[1] / "src"
guide = (src / "Guide.swift").read_text()
assert "Zurück zur Signaturkarte" not in guide + (src / "main.swift").read_text()
labels = ["Signaturkarte in Vorschau öffnen", 'Button("Signaturkarte öffnen"', "Unterschrift auswählen, einsetzen und bestätigen"]
positions = [guide.index(label) for label in labels]
assert positions == sorted(positions)

# AC-2: The drop target contains the trash button and precedes film help.
main = (src / "main.swift").read_text()
assert "PDFs auswählen" not in main and "Im Finder zeigen" not in main
assert main.index("stack.addArrangedSubview(drop)") < main.index("Probleme?")
assert "drop.addSubview(resetButton)" in main and '"trash"' in main

# AC-3: Visible product name and executable must agree across builds.
import plistlib
info = plistlib.loads((src / "Info.plist").read_bytes())
assert info["CFBundleDisplayName"] == info["CFBundleName"] == "Königsblau"
assert info["CFBundleExecutable"] == "Koenigsblau"
assert 'window.title = "Königsblau"' in main

# AC-4: Idle mode has no status caption. Processing and results still have one.
assert '"Bereit"' not in main, "AC-4 – remove the idle caption"
assert "Probleme?" in main and "Hier noch mal der Anleitungsfilm" in main
assert "Verarbeitung läuft" in main and "Keine Kopie erstellt" in main

# AC-6 / AC-7: Page previews and a multi-file drop are discoverable.
assert "Ein oder mehrere PDFs hierher ziehen" in main, "AC-7 – mention batch input in the drop target"
assert "Seite vergrößern" in (src / "ResultPages.swift").read_text(), "AC-6 – expose the page preview"
