#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
python3 tests/distribution.py "$(cat "$work/last-app")" "${PUBLIC_UPDATES:-0}"
cd src
python3 ../tests/onboarding.py
swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -O -import-objc-header Bridge.h Ink.swift DropView.swift Card.swift Film.swift ../tests/main.swift "$work/Bridge.o" "$work/qb/libqpdf/libqpdf.a" "$work/jb/libjpeg.a" -lc++ -lz -o "$work/Smoke"
"$work/Smoke"

swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -F "$work/sparkle" -framework Sparkle -Xlinker -rpath -Xlinker "$work/sparkle" Updates.swift ../tests/update_ui.swift -o "$work/CheckUpdates"
"$work/CheckUpdates"
