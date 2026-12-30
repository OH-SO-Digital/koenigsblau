"""AC-9 through AC-11. Inspect a built bundle without accessing any profiles."""
import base64
from pathlib import Path
import plistlib
import sys

root = Path(__file__).resolve().parents[1]
app = Path(sys.argv[1]) / "Contents"
resources = app / "Resources"
info = plistlib.loads((app / "Info.plist").read_bytes())
company = "OH-SO Digital GmbH"
assert company in info["NSHumanReadableCopyright"], "AC-9: rights holder missing in Finder"
legal = (resources / "de.lproj/Impressum.txt").read_text()
assert legal == (root / "Impressum.txt").read_text()
for text in [company, "Matthias Schrader", "Harkortstraße 95", "22765 Hamburg",
             "hi@oh-so.com", "Amtsgericht Hamburg", "HRB 181942", "DE364225367",
             "Geschäftsführung", "Apache License 2.0"]:
    assert text in legal, text
# AC-20: check the resources the user can open in the delivered application.

def test_ac20_project_links():
    repository = "https://github.com/OH-SO-Digital/koenigsblau"
    for locale in ("de", "en"):
        notice = (resources / f"{locale}.lproj/Impressum.txt").read_text()
        assert repository in notice.splitlines()[:14], f"AC-20: {locale} repository missing above the fold"
    assert repository in (resources / "Lizenzen/NOTICE").read_text()
    shortcut = next((resources / "Lizenzen").glob("*.webloc"))
    assert plistlib.loads(shortcut.read_bytes()) == {"URL": repository}


test_ac20_project_links()
print("OK – AC-20 project link in both notices and licenses")
for name in ["NOTICE", "LICENSE"]:
    assert (resources / "Lizenzen" / name).read_bytes() == (root / name).read_bytes()
assert company in (root / "NOTICE").read_text()
assert b"Permission is hereby granted" in (resources / "Lizenzen/Sparkle-LICENSE.txt").read_bytes()
assert "Impressum und Datenschutz" in (root / "src/main.swift").read_text()
print("OK – AC-9 legal information, author and bundled licenses")

# AC-18, AC-19 and AC-27. The automatic card is limited to one app-owned folder.
entitlements = root / "src/App.entitlements"
assert entitlements.is_file(), "AC-18: sandbox entitlements missing"
assert plistlib.loads(entitlements.read_bytes()) == {
    "com.apple.security.app-sandbox": True,
    "com.apple.security.files.user-selected.read-write": True,
    "com.apple.security.temporary-exception.files.home-relative-path.read-write": ["/.koenigsblau/"],
}
icon = root / "Resources/AppIcon.icns"
assert icon.is_file() and icon.read_bytes() == (resources / icon.name).read_bytes(), "AC-19: release icon missing"
print("OK – AC-18 App Sandbox, AC-19 versioned icon")
assert (app / "Frameworks/Sparkle.framework/Sparkle").is_file()
assert len(base64.b64decode(info["SUPublicEDKey"], validate=True)) == 32
for key in ["SURequireSignedFeed", "SUVerifyUpdateBeforeExtraction", "SURequireFeedBundleIdentifier"]:
    assert info[key] is True, key
for key in ["SUSendProfileInfo", "SUAllowsAutomaticUpdates", "SUAutomaticallyUpdate"]:
    assert info[key] is False, key
# AC-10: public builds must use both sandboxed Sparkle helper services.
for key in ("SUEnableInstallerLauncherService", "SUEnableDownloaderService"):
    assert info.get(key, False) is (sys.argv[2] == "1"), f"AC-10: {key}"
assert info["SUScheduledCheckInterval"] == 86400, "AC-10: check interval"
if sys.argv[2] == "1":
    assert info["SUFeedURL"] == "https://github.com/OH-SO-Digital/koenigsblau/releases/latest/download/appcast.xml"
    assert "SUEnableAutomaticChecks" not in info  # Sparkle asks on second launch.
else:
    assert sys.argv[2] == "0" and "SUFeedURL" not in info, "AC-10: private build reached public channel"
print("OK – AC-10 signed updates, correct channel, no silent installs or profiling")
