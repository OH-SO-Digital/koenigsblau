#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
app=$(cd "$1" && pwd)
target=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
[[ ! -e "$target" && "$app" -ef "$(dirname "$app")/Königsblau.app" ]]
codesign --verify --deep --strict "$app"
art=$(mktemp -d "$(dirname "$target")/artwork.XXXXXXXX")
swift -module-cache-path "$art/cache" "$here/../tools/Installer.swift" "$art"
uv run --no-project --with dmgbuild==2.0.0 python "$here/installer.py" "$app" "$art/install.png" "$target"
hdiutil verify "$target" >/dev/null
mount=$(mktemp -d "$art/volume.XXXXXXXX")
hdiutil attach -readonly -nobrowse -mountpoint "$mount" "$target" >/dev/null
trap 'hdiutil detach "$mount" >/dev/null' EXIT
uv run --no-project --with dmgbuild==2.0.0 python "$here/../tests/installer.py" "$mount"
