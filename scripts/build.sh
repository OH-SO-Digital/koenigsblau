#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
[[ "$work" = /* && "$(uname -m)" = arm64 ]]
bash scripts/deps.sh "$work"
cd src
clang++ -std=c++20 -fobjc-arc -O2 -mmacosx-version-min=13.0 -I"$work/qpdf-12.4.4/include" -c Bridge.mm -o "$work/Bridge.o"
swiftc -swift-version 5 -module-cache-path "$work/cache" -target arm64-apple-macosx13.0 -O -import-objc-header Bridge.h Localization.swift Ink.swift DropView.swift Card.swift Film.swift Guide.swift ResultPages.swift Updates.swift main.swift -F "$work/sparkle" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks "$work/Bridge.o" "$work/qb/libqpdf/libqpdf.a" "$work/jb/libjpeg.a" -lc++ -lz -o "$work/Koenigsblau"
swiftc -module-cache-path "$work/cache" Icon.swift -o "$work/make-icon"
"$work/make-icon" "$work/AppIcon.iconset"
cd ..
stage=$(mktemp -d "$work/stage.XXXXXXXX")
APP="$stage/Königsblau.app"
L="$APP/Contents/Resources/Lizenzen"
mkdir -p "$APP/Contents/MacOS" "$L"
cp "$work/Koenigsblau" "$APP/Contents/MacOS/"
cp src/Info.plist "$APP/Contents/"
cp -R Resources/de.lproj Resources/en.lproj "$APP/Contents/Resources/"
cp LICENSE NOTICE "$L/"
cp Impressum.txt "$APP/Contents/Resources/de.lproj/"
cp "$work/sparkle/LICENSE" "$L/Sparkle-LICENSE.txt"
mkdir -p "$APP/Contents/Frameworks"
ditto "$work/sparkle/Sparkle.framework" "$APP/Contents/Frameworks/Sparkle.framework"
case "${PUBLIC_UPDATES:-0}" in
    0) ;;
    1) plutil -insert SUFeedURL -string 'https://github.com/OH-SO-Digital/koenigsblau/releases/latest/download/appcast.xml' "$APP/Contents/Info.plist" ;;
    *) echo "PUBLIC_UPDATES muss 0 oder 1 sein." >&2; exit 1 ;;
esac
cp "$work/qpdf-12.4.4/NOTICE.md" "$L/qpdf-NOTICE.md"
cp "$work/qpdf-12.4.4/LICENSE.txt" "$L/qpdf-LICENSE.txt"
cp "$work/libjpeg-turbo-3.2.2/LICENSE.md" "$L/libjpeg-LICENSE.md"
cp "$work/libjpeg-turbo-3.2.2/README.ijg" "$L/"
cd "$work"
python3 - "$APP" <<'PY'
from pathlib import Path
import struct, sys
parts = []
for tag, name in [(b'icp4','icon_16x16'), (b'icp5','icon_32x32'),
                  (b'icp6','icon_32x32@2x'), (b'ic07','icon_128x128'),
                  (b'ic08','icon_256x256'), (b'ic09','icon_512x512'),
                  (b'ic10','icon_512x512@2x')]:
    png = (Path('AppIcon.iconset') / (name+'.png')).read_bytes()
    parts.append(tag + struct.pack('>I', len(png)+8) + png)
body = b''.join(parts)
(Path(sys.argv[1])/'Contents/Resources/AppIcon.icns').write_bytes(b'icns'+struct.pack('>I',len(body)+8)+body)
PY
# Optional local artwork is embedded before signing. Never copy a legacy bundle.
if [[ -n "${PERSONAL_ICON:-}" ]]; then
    cp -X "$PERSONAL_ICON" "$APP/Contents/Resources/AppIcon.icns"
fi
echo "$APP" > "$work/last-app"
echo "$stage"
