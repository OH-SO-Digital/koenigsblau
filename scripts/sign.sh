#!/bin/bash
set -euo pipefail
: "${SIGN_IDENTITY:?}"
app=$1
framework="$app/Contents/Frameworks/Sparkle.framework"
helpers="$framework/Versions/B"
# Sign nested code inside out. Never grant the app a library validation exception.
sign() {
    codesign --force --timestamp --options runtime --sign "$SIGN_IDENTITY" "$@"
}
sign "$helpers/XPCServices/Installer.xpc"
sign --preserve-metadata=entitlements "$helpers/XPCServices/Downloader.xpc"
sign "$helpers/Autoupdate"
sign "$helpers/Updater.app"
sign "$framework"
entitlements="$(cd "$(dirname "$0")/.." && pwd)/src/App.entitlements"
if plutil -extract SUFeedURL raw "$app/Contents/Info.plist" >/dev/null 2>&1; then
    tmp=$(mktemp -d)
    trap 'rm -f "$tmp/Public.plist"; rmdir "$tmp"' EXIT
    cp "$entitlements" "$tmp/Public.plist"
    entitlements="$tmp/Public.plist"
    identifier=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
    /usr/libexec/PlistBuddy -c 'Add :com.apple.security.temporary-exception.mach-lookup.global-name array' \
        -c "Add :com.apple.security.temporary-exception.mach-lookup.global-name:0 string $identifier-spks" \
        -c "Add :com.apple.security.temporary-exception.mach-lookup.global-name:1 string $identifier-spki" "$entitlements"
fi
sign --entitlements "$entitlements" "$app"
codesign --verify --deep --strict "$app"
