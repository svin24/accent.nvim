#!/usr/bin/env bash
# Records the demo as lossless PNG frames, then encodes:
#   showcase.mp4    1920x1080-ish H.264, near-lossless (for sharing, not committed)
#   ../showcase.gif 960 wide (README)
# Needs vhs and ffmpeg, e.g.: nix shell nixpkgs#vhs nixpkgs#ffmpeg -c ./record.sh
set -euo pipefail
cd "$(dirname "$0")"
rm -rf frames.png .tmp
mkdir .tmp
# vhs moves its frame directory with a rename: keep its temp dir on this disk
TMPDIR="$PWD/.tmp" vhs showcase.tape
rm -rf .tmp

# vhs can't capture at a steady rate (busy redraws like the rainbow get fewer
# frames), so its own videos run too fast in places. Each frame file is
# written the moment it's captured, so use the file times as timestamps:
# every frame is shown until the next one was taken.
timeline() { # $1 = text|cursor
  local prev='' file t
  echo 'ffconcat version 1.0'
  for file in frames.png/frame-"$1"-*.png; do
    t=$(stat -c %.9Y frames.png/frame-text-"${file##*-}")
    if [[ -n $prev ]]; then
      awk -v a="$prev" -v b="$t" 'BEGIN { printf "duration %.6f\n", b - a }'
    fi
    echo "file '${file##*/}'"
    prev=$t
  done
  echo 'duration 1.0' # hold the last frame
}
timeline text > frames.png/text.ffconcat
timeline cursor > frames.png/cursor.ffconcat

# vhs captures text and cursor as separate layers; stack them again
in=(-f concat -safe 0 -i frames.png/text.ffconcat -f concat -safe 0 -i frames.png/cursor.ffconcat)

# crf 10 + tune animation keeps flat colors and thin text clean; explicit
# BT.709 tagging so players don't shift the colors; yuv420p so it plays
# everywhere (X, browsers, phones).
ffmpeg -loglevel error -y "${in[@]}" \
  -filter_complex '[0][1]overlay,fps=30,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p' \
  -c:v libx264 -preset veryslow -tune animation -crf 10 -profile:v high \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv \
  -movflags +faststart showcase.mp4

ffmpeg -loglevel error -y "${in[@]}" \
  -filter_complex '[0][1]overlay,fps=15,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a' \
  ../showcase.gif
