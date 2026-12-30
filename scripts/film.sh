#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
mkdir -p "$work/film"
cp Resources/Anleitung.mp4 "$work/film/Signaturkarte.mp4"
