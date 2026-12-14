#!/usr/bin/env bash
# Render packed resources under a graphical display, using separate save data.
set -euo pipefail
cd "$(dirname "$0")/.."
source ci/version.sh
base=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export ZERO_SHOTS="$base/build/frames/$version"
mkdir -p "$ZERO_SHOTS" build/logs
unzip -q "build/$apk" 'assets/*' -d "$tmp"
export XDG_DATA_HOME="$tmp/test"
render() {
  local name=$1 log="$base/build/logs/$1.log"
  shift
  if ! timeout 480 godot --path "$tmp/assets" --audio-driver Dummy "$@" >"$log" 2>&1 || grep -q 'ERROR:' "$log"; then
    tail -20 "$log" >&2
    exit 1
  fi
}
render screens --fixed-fps 30 --resolution 1520x704 --script "$base/ci/screens.gd"
grep -Fx 'Visual walkthrough OK' build/logs/screens.log
cd "$ZERO_SHOTS"
ffmpeg -v error -y -i descent.png -i street.png -i crossing.png -i gate.png \
  -filter_complex 'vstack=inputs=4,scale=960:-2' -frames:v 1 -q:v 3 gallery.jpg
if [[ ${1:-} == movie ]]; then
  export ZERO_FRAMES="$tmp"
  render movie --resolution 1152x648 --fixed-fps 24 --script "$base/ci/movie.gd"
  grep -Fx 'Movie OK' "$base/build/logs/movie.log"
  ffmpeg -v error -framerate 24 -i "$tmp/%03d.png" -i "$base/assets/audio/lower.wav" -af "afade=t=out:st=11:d=1" -shortest -c:a aac -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart -y preview.mp4
  ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,nb_frames,duration preview.mp4
fi
