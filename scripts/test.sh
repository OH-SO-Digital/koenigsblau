#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
python3 tests/ci_config.py
python3 tests/localization.py "$(cat "$work/last-app")"
python3 tests/distribution.py "$(cat "$work/last-app")" "${PUBLIC_UPDATES:-0}"
cd src
python3 ../tests/onboarding.py
swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -O -import-objc-header Bridge.h Localization.swift Ink.swift DropView.swift Card.swift Film.swift ../tests/main.swift "$work/Bridge.o" "$work/qb/libqpdf/libqpdf.a" "$work/jb/libjpeg.a" -lc++ -lz -o "$work/Smoke"
"$work/Smoke"
# Exercise the macOS bundle resolver without changing preferences or using the user's profile.
testapp=$(mktemp -d "$work/localization.XXXXXXXX")/Locale.app/Contents
mkdir -p "$testapp/MacOS" "$testapp/Resources"
cp "$work/Smoke" "$testapp/MacOS/Locale"
built=$(cat "$work/last-app")
cp "$built/Contents/Info.plist" "$testapp/"
plutil -replace CFBundleIdentifier -string org.example.KoenigsblauLocaleTest "$testapp/Info.plist"
plutil -replace CFBundleExecutable -string Locale "$testapp/Info.plist"
cp -R "$built/Contents/Resources/"{de,en}.lproj "$testapp/Resources/"
"$testapp/MacOS/Locale" de --locale-test -AppleLanguages '(de-AT)'
"$testapp/MacOS/Locale" en --locale-test -AppleLanguages '(en-GB)'
"$testapp/MacOS/Locale" en --locale-test -AppleLanguages '(fr)'

swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -F "$work/sparkle" -framework Sparkle -Xlinker -rpath -Xlinker "$work/sparkle" Localization.swift Updates.swift ../tests/update_ui.swift -o "$work/CheckUpdates"
"$work/CheckUpdates"
