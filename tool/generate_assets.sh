#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

fonts="build/readme_fonts"
mkdir -p "$fonts"
fetch_font() {
  [ -f "$fonts/$1" ] || curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/$2" -o "$fonts/$1"
}
fetch_font InstrumentSerif-Regular.ttf "instrumentserif/InstrumentSerif-Regular.ttf"
fetch_font InstrumentSans.ttf "instrumentsans/InstrumentSans%5Bwdth,wght%5D.ttf"

rm -rf build/readme_frames
flutter test tool/render_readme_assets.dart

img2webp -loop 0 -d 33 -lossless -m 3 build/readme_frames/hero/frame_*.png -o doc/screenshots/hero.webp

rm -rf build/readme_frames
ls -lh doc/screenshots/hero.webp
