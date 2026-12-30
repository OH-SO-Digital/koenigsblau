#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="${WORK:-$PWD/.build}"
mkdir -p "$work/film"
for language in de en; do
    for theme in "" "-Dark"; do
        cp "Resources/$language.lproj/Anleitung$theme.mp4" "$work/film/Koenigsblau-$language$theme.mp4"
        cp "Resources/$language.lproj/Intro$theme.mp4" "$work/film/Intro-$language$theme.mp4"
    done
done
