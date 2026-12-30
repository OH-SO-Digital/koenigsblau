"""AC-11: Check a generated Sparkle feed against the notarized application."""
from pathlib import Path
import plistlib
import subprocess
import sys
import xml.etree.ElementTree as ET

app, folder, tools = map(Path, sys.argv[1:])
info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
version, build = info["CFBundleShortVersionString"], info["CFBundleVersion"]
tag = f"v{version}-{build}"
name = f"Koenigsblau-{version}-{build}-update.zip"
feed = folder / "appcast.xml"
subprocess.run([tools / "sign_update", "--account", "OH-SO-Digital.koenigsblau", "--verify", feed], check=True)
ns = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
channel = ET.parse(feed).find("channel")
assert channel.findtext(ns + "bundleIdentifier") == info["CFBundleIdentifier"]
item, = channel.findall("item")
assert item.findtext(ns + "version") == build and item.findtext(ns + "shortVersionString") == version
asset = item.find("enclosure")
assert asset.get("url") == f"https://github.com/OH-SO-Digital/koenigsblau/releases/download/{tag}/{name}"
assert int(asset.get("length")) == (folder / name).stat().st_size
subprocess.run([tools / "sign_update", "--account", "OH-SO-Digital.koenigsblau", "--verify",
                folder / name, asset.attrib[ns + "edSignature"]], check=True)
print("OK – AC-11 signed feed, build, bundle ID and update archive")
