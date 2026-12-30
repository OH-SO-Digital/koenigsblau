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
sign "$app"
codesign --verify --deep --strict "$app"
