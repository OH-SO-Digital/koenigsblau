#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
app=$1
out=$2
tools="$3/sparkle/bin"
account=OH-SO-Digital.koenigsblau
channel=https://github.com/OH-SO-Digital/koenigsblau/releases
read_info() {
    plutil -extract "$1" raw "$app/Contents/Info.plist"
}
[[ "$(read_info SUFeedURL 2>/dev/null)" = "$channel/latest/download/appcast.xml" ]] || {
    echo "Dieser Build hat keinen öffentlichen Update-Kanal." >&2
    exit 1
}
[[ "$(read_info SUPublicEDKey)" = "$("$tools/generate_keys" --account "$account" -p)" ]]
version=$(read_info CFBundleShortVersionString)
build=$(read_info CFBundleVersion)
tag="v$version-$build"
codesign --verify --deep --strict "$app"
mkdir "$out/updates"
zip="$out/updates/Koenigsblau-$version-$build-update.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
"$tools/generate_appcast" --account "$account" --maximum-deltas 0 \
    --download-url-prefix "$channel/download/$tag/" "$out/updates"
python3 "$here/../tests/feed.py" "$app" "$out/updates" "$tools"
