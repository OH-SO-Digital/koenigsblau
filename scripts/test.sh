#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
cd src
swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -O -import-objc-header Bridge.h Ink.swift Card.swift Film.swift ../tests/main.swift "$work/Bridge.o" "$work/qb/libqpdf/libqpdf.a" "$work/jb/libjpeg.a" -lc++ -lz -o "$work/Smoke"
"$work/Smoke"
