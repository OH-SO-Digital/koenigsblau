#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
[[ "$work" = /* && "$(uname -m)" = arm64 ]]
bash scripts/deps.sh "$work"
cd src
clang++ -std=c++20 -fobjc-arc -O2 -mmacosx-version-min=13.0 -I"$work/qpdf-12.4.4/include" -c Bridge.mm -o "$work/Bridge.o"
swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -O -import-objc-header Bridge.h Localization.swift Ink.swift DropView.swift Card.swift Film.swift Guide.swift ResultPages.swift Updates.swift main.swift -F "$work/sparkle" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks "$work/Bridge.o" "$work/qb/libqpdf/libqpdf.a" "$work/jb/libjpeg.a" -lc++ -lz -o "$work/Koenigsblau"
cd ..
stage=$(mktemp -d "$work/stage.XXXXXXXX")
APP="$stage/Königsblau.app"
L="$APP/Contents/Resources/Lizenzen"
mkdir -p "$APP/Contents/MacOS" "$L"
cp "$work/Koenigsblau" "$APP/Contents/MacOS/"
cp src/Info.plist "$APP/Contents/"
cp -R Resources/de.lproj Resources/en.lproj "$APP/Contents/Resources/"
cp LICENSE NOTICE "$L/"
plutil -create xml1 "$L/Königsblau – GitHub.webloc"
plutil -insert URL -string "https://github.com/OH-SO-Digital/koenigsblau" "$L/Königsblau – GitHub.webloc"
cp Impressum.txt "$APP/Contents/Resources/de.lproj/"
cp "$work/sparkle/LICENSE" "$L/Sparkle-LICENSE.txt"
mkdir -p "$APP/Contents/Frameworks"
ditto "$work/sparkle/Sparkle.framework" "$APP/Contents/Frameworks/Sparkle.framework"
case "${PUBLIC_UPDATES:-0}" in
    0) ;;
    1) plutil -insert SUEnableInstallerLauncherService -bool YES "$APP/Contents/Info.plist"
       plutil -insert SUEnableDownloaderService -bool YES "$APP/Contents/Info.plist"
       plutil -insert SUFeedURL -string 'https://github.com/OH-SO-Digital/koenigsblau/releases/latest/download/appcast.xml' "$APP/Contents/Info.plist" ;;
    *) echo "PUBLIC_UPDATES muss 0 oder 1 sein." >&2; exit 1 ;;
esac
cp "$work/qpdf-12.4.4/NOTICE.md" "$L/qpdf-NOTICE.md"
cp "$work/qpdf-12.4.4/LICENSE.txt" "$L/qpdf-LICENSE.txt"
cp "$work/libjpeg-turbo-3.2.2/LICENSE.md" "$L/libjpeg-LICENSE.md"
cp "$work/libjpeg-turbo-3.2.2/README.ijg" "$L/"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
echo "$APP" > "$work/last-app"
echo "$stage"
