#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
app=$(cd "$1" && pwd)
target=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
[[ ! -e "$target" && "$(basename "$app")" = "Unterschrift Blau.app" ]]
codesign --verify --deep --strict "$app"
art=$(mktemp -d "$(dirname "$target")/artwork.XXXXXXXX")
swift -module-cache-path "$art/cache" "$here/../tools/Installer.swift" "$art"
uv run --no-project --with dmgbuild==2.0.0 python "$here/installer.py" "$app" "$art/install.png" "$target"
hdiutil verify "$target" >/dev/null
