"""Finder layout for the signed macOS application."""
import os
import sys
import unicodedata
import dmgbuild

app, artwork, destination = sys.argv[1:]
# Match the decomposed filename on the HFS+ volume in Finder's Iloc record.
name = unicodedata.normalize("NFD", os.path.basename(app))
dmgbuild.build_dmg(destination, "Königsblau installieren", settings={
    "format": "UDZO",
    "files": [app],
    "symlinks": {"Programme": "/Applications"},
    "background": artwork,
    "window_rect": ((150, 150), (720, 400)),
    "icon_locations": {name: (160, 204), "Programme": (560, 204)},
    "icon_size": 124,
    "text_size": 14,
    "default_view": "icon-view",
    "show_toolbar": False,
    "show_sidebar": False,
    "show_status_bar": False,
    "show_pathbar": False,
    "arrange_by": None,
})
