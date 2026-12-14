#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
godot --version | grep '^4\.4\.1\.stable'
grep -Fxq 'textures/vram_compression/import_etc2_astc=true' project.godot || {
  echo "Android export requires ETC2/ASTC in project.godot" >&2
  exit 1
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p build
apk=ZERO_SIGNAL_v0.0.3-arm64.apk
godot --headless --import 2>&1 | tee "$tmp/import.log"
XDG_DATA_HOME="$tmp/test-data" timeout 30 godot --headless --fixed-fps 60 --script ci/smoke.gd 2>&1 | tee "$tmp/smoke.log"
grep -Fxq 'ZERO SIGNAL smoke OK' "$tmp/smoke.log"
godot --headless --export-debug Android "$tmp/$apk" 2>&1 | tee "$tmp/export.log"
if grep -E 'SCRIPT ERROR:|ERROR:' "$tmp"/*.log; then exit 1; fi
bash ci/verify.sh "$tmp/$apk"
cp "$tmp/$apk" "$tmp/$apk.sha256" build/
