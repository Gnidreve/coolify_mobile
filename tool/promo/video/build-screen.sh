#!/usr/bin/env bash
# build-screen.sh <clip-ordner> <ziel-ordner>: schneidet den Bildschirminhalt des Handys von 2,0 s bis 22,4 s der Timeline
# zusammen und legt ihn als Bildfolge ab, 00000.jpg = 2,0 s.
# Quellclips sind BT.601 ohne Tag -> nach BT.709 konvertiert und getaggt (sonst Farbstich).
# Jedes Segment haelt sein letztes Bild, die 250-ms-Blenden verbrauchen so kein Material ausserhalb der Ausschnitte.
set -euo pipefail
C="scale=in_color_matrix=bt601:in_range=tv:out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv444p"
# seg <input> <von> <bis> <tempo> <laenge> <name>
seg(){ echo "[$1:v]trim=$2:$3,setpts=(PTS-STARTPTS)/$4,fps=60,$C,tpad=stop_mode=clone:stop_duration=2,trim=0:$5,setpts=PTS-STARTPTS,settb=1/60[$6];"; }
X="xfade=transition=fade:duration=0.25"
F="$(seg 0 0 3.0 1 3.25 a)
$(seg 1 0.4 2.6 1 2.2 b1)
$(seg 1 2.6 7.8 2.5 2.333333 b2)
$(seg 1 9.9 11.6 1 1.966667 b3)
$(seg 2 2.9 7.5 1 4.85 c)
$(seg 3 0.4 5.1 1.3 3.85 d)
$(seg 4 1.3 2.5 1 1.45 e1)
$(seg 4 5.2 6.6 1 2.0 e2)
[b1][b2]concat=n=2:v=1,settb=1/60,fps=60[b];
[a][b]$X:offset=3[v1];
[v1][b3]$X:offset=7.283333[v2];
[v2][c]$X:offset=9[v3];
[v3][d]$X:offset=13.6[v4];
[v4][e1]$X:offset=17.2[v5];
[v5][e2]$X:offset=18.4,format=yuv420p[v]"
S="$1"; O="$2"; rm -rf "$O"; mkdir -p "$O"
ffmpeg -v error -y -i $S/01-dashboard.mp4 -i $S/02-live-log.mp4 -i $S/03-redeploy.mp4 -i $S/04-add-resource.mp4 -i $S/05-light-mode.mp4 \
  -filter_complex "$F" -map "[v]" -an -q:v 2 -start_number 0 "$O/%05d.jpg"
