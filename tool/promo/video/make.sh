#!/usr/bin/env bash
# Builds the README video from the app itself, see README.md here.
#   make.sh             film the app, then render
#   make.sh --no-film   render with the clips already in build/promo
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/../../.."
CLIPS=build/promo WORK=build/promo/video FRAMES=1440 JOBS="${JOBS:-4}"

[ "${1:-}" = --no-film ] || flutter test tool/promo/record.dart
[ -d "$HERE/node_modules" ] || (cd "$HERE" && npm ci)

rm -rf "$WORK"; mkdir -p "$WORK/assets/fonts" "$WORK/frames"
cp "$HERE/index.html" "$WORK/"
cp "$HERE/node_modules/gsap/dist/gsap.min.js" "$WORK/assets/"
cp lib/assets/coolify-logo.svg "$WORK/assets/logo.svg"
cp lib/assets/fonts/Geist-{Regular,Bold}.ttf "$WORK/assets/fonts/"
python3 "$HERE/build-glow.py" "$WORK/assets/glow.png"
bash "$HERE/build-screen.sh" "$CLIPS" "$WORK/screen"

pids=()
for ((job = 0; job < JOBS; job++)); do
  node "$HERE/render.cjs" "$WORK" $((FRAMES * job / JOBS)) $((FRAMES * (job + 1) / JOBS)) &
  pids+=($!)
done
for pid in "${pids[@]}"; do wait "$pid"; done

bash "$HERE/encode.sh" "$WORK/frames" "$WORK/out"
rm -rf "$WORK/frames" "$WORK/screen" # about 1 GB
cp "$WORK/out/coolify-mobile.webp" .github/assets/coolify-mobile.webp
echo "Updated .github/assets/coolify-mobile.webp; the MP4 and the poster are in $WORK/out"
