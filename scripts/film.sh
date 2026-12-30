#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
mkdir -p "$work/film"
swiftc -O -module-cache-path "$work/cache" src/Film.swift tools/main.swift -o "$work/film/render"
cd "$work/film"
./render --existing --frames
./render --frames
./render | ffmpeg -loglevel error -y -f rawvideo -pixel_format rgba -video_size 1120x720 -framerate 24 -i - -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart Signaturkarte.mp4
