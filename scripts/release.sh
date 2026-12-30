#!/bin/bash
set -euo pipefail
: "${SIGN_IDENTITY:?}" "${NOTARY_PROFILE:?}"
here=$(cd "$(dirname "$0")" && pwd)
cd "$1"
app="Königsblau.app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
out=$(mktemp -d "../release.XXXXXXXX")
dmg="$out/Königsblau-$version.dmg"
notarize() {
    xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" --wait --timeout 10m
    xcrun stapler staple "$2"
    xcrun stapler validate "$2"
}
shopt -s nullglob dotglob
items=(*)
[[ ${#items[@]} -eq 1 && "${items[0]}" -ef "$app" ]]
codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$app"
codesign --verify --deep --strict "$app"
ditto -c -k --keepParent "$app" "$out/App.zip"
notarize "$out/App.zip" "$app"
spctl -a -vv -t execute "$app"
bash "$here/installer.sh" "$app" "$dmg"
codesign --timestamp --sign "$SIGN_IDENTITY" "$dmg"
notarize "$dmg" "$dmg"
spctl -a -vv -t open --context context:primary-signature "$dmg"
shasum -a 256 "$dmg"
