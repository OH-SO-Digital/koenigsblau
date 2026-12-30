#!/bin/bash
set -euo pipefail
: "${SIGN_IDENTITY:?}" "${NOTARY_PROFILE:?}"
here=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$1/.." && pwd)
cd "$1"
app="Königsblau.app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
build=$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")
out=$(mktemp -d "$work/release.XXXXXXXX")
dmg="$out/Koenigsblau-$version-$build.dmg"
notarize() {
    xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" --wait --timeout 10m
    xcrun stapler staple "$2"
    xcrun stapler validate "$2"
}
shopt -s nullglob dotglob
items=(*)
[[ ${#items[@]} -eq 1 && "${items[0]}" -ef "$app" ]]
bash "$here/sign.sh" "$app"
ditto -c -k --keepParent "$app" "$out/App.zip"
notarize "$out/App.zip" "$app"
spctl -a -vv -t execute "$app"
bash "$here/installer.sh" "$app" "$dmg"
codesign --timestamp --sign "$SIGN_IDENTITY" "$dmg"
notarize "$dmg" "$dmg"
spctl -a -vv -t open --context context:primary-signature "$dmg"
if plutil -extract SUFeedURL raw "$app/Contents/Info.plist" >/dev/null 2>&1; then
    bash "$here/update-package.sh" "$app" "$out" "$work"
    echo "Release v$version-$build"
    shasum -a 256 "$out/updates/"*.zip "$out/updates/appcast.xml"
fi
shasum -a 256 "$dmg"
