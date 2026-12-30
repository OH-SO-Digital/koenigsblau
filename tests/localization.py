"""AC-12 / AC-13. Validate translations, placeholders and all localized assets."""
from pathlib import Path
import plistlib, re, subprocess, sys
from collections import Counter

contents = Path(sys.argv[1]) / "Contents"
info = plistlib.loads((contents / "Info.plist").read_bytes())
assert info.get("CFBundleDevelopmentRegion") == "en", "AC-12: no English fallback"
assert "NSRequiresAquaSystemAppearance" not in info
tables = {}
for lang in ("de", "en"):
    root = contents / "Resources" / (lang + ".lproj")
    table = plistlib.loads(subprocess.check_output(["plutil", "-convert", "xml1", "-o", "-", root / "Localizable.strings"]))
    tables[lang] = table
    assert "OH-SO Digital GmbH" in (root / "Impressum.txt").read_text()
    for theme in ("", "-Dark"):
        intro = root / ("Intro" + theme + ".mp4")
        assert intro.is_file() and intro.stat().st_size > 100000, f"AC-15: missing {intro.name} in {lang}"
        assert (root / ("Anleitung" + theme + ".mp4")).stat().st_size > 100000
assert tables["de"].keys() == tables["en"].keys()
for lang, label in [("de", "Königsblau auf GitHub"), ("en", "Königsblau on GitHub")]:
    assert tables[lang].get("Königsblau auf GitHub") == label, f"AC-14: missing {lang} GitHub link"
for key, de in tables["de"].items():
    en = tables["en"][key]
    assert de and en and Counter(re.findall(r"%(?:ld|@|d)", de)) == Counter(re.findall(r"%(?:ld|@|d)", en)), key
for source in (Path(__file__).resolve().parents[1] / "src").glob("*.swift"):
    for key in re.findall(r'\bL\("([^"]+)"', source.read_text()):
        assert key in tables["en"], (source, key)
print("OK – AC-12 / AC-13 bilingual resources, formatting and movies")

guide = (Path(__file__).resolve().parents[1] / "src/Guide.swift").read_text()
for key in re.findall(r'(?:step\(\d+, |Text\(|Button\(|Label\()"([^"]+)"', guide):
    assert key in tables["en"], key
bridge = (Path(__file__).resolve().parents[1] / "src/Bridge.mm").read_text()
for key in re.findall(r'_problem=@"([^"]+)"', bridge):
    assert key in tables["en"], key
