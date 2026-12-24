#!/usr/bin/env bash
# encode.sh <ordner-mit-png-frames> <ziel-ordner>: Master, Loop-WebP und Poster aus der 60-fps-Bildfolge
set -euo pipefail
F="$1"; O="$2"; mkdir -p "$O"; P="$F/frame_%06d.png"
V="scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p"
T="-color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv"
ffmpeg -v error -y -framerate 60 -i "$P" -vf "$V" -an -c:v libx264 -preset slow -crf 15 \
  -aq-mode 3 -profile:v high $T -movflags +faststart "$O/coolify-mobile.mp4" &
MP4=$!
# jedes 3. Bild = exakt 20 fps. Bewusst libwebp statt libwebp_anim: dessen Teilbilder hinterlassen Blockreste im Schein
ffmpeg -v error -y -framerate 60 -i "$P" -vf "select='not(mod(n,3))',setpts=N/20/TB,scale=960:-1:flags=lanczos" -r 20 \
  -an -c:v libwebp -quality 82 -compression_level 5 -loop 0 "$O/coolify-mobile.webp" &
WEBP=$!
# Poster: 4,75 s, letztes voll stehendes Bild der Szene 2
cp "$(printf "$P" 285)" "$O/coolify-mobile-poster.png"
wait $MP4; wait $WEBP
ls -la "$O"
