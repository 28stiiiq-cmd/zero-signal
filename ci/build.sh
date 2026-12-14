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
apk=ZERO_SIGNAL_v0.2.0.apk
godot --headless --import 2>&1 | tee "$tmp/import.log"
run_test() {
  local name=$1 path=$2 script=$3
  XDG_DATA_HOME="$tmp/test-$name" timeout 45 godot --headless --path "$path" --fixed-fps 60 --script "$PWD/ci/$script.gd" 2>&1 | tee "$tmp/$name.log"
  grep -Fxq "ZERO SIGNAL ${script%_test} OK" "$tmp/$name.log"
}
run_test state . state_test
run_test layout . layout_test
run_test play . smoke
godot --headless --export-debug Android "$tmp/export.apk" 2>&1 | tee "$tmp/export.log"
if [[ -n ${ZERO_KEYSTORE:-} ]]; then
  signer="$ANDROID_HOME/build-tools/34.0.0/apksigner"
  "$signer" sign --ks "$ZERO_KEYSTORE" --ks-key-alias zerosignal \
    --ks-pass "file:${ZERO_PASSWORD_FILE:?}" --out "$tmp/$apk" "$tmp/export.apk"
  "$signer" verify --print-certs "$tmp/$apk" | grep -Fx "Signer #1 certificate SHA-256 digest: $(cat ci/test-cert.sha256)"
elif [[ ${CHECK_ONLY:-} == 1 ]]; then
  mv "$tmp/export.apk" "$tmp/$apk"
else
  echo 'Missing signing key. Use CHECK_ONLY=1 for a disposable build without publication.' >&2
  exit 1
fi
bash ci/verify.sh "$tmp/$apk" | tee "$tmp/verification.log"
unzip -q "$tmp/$apk" 'assets/*' -d "$tmp/unpacked"
run_test packaged "$tmp/unpacked/assets" smoke
if grep -E 'SCRIPT ERROR:|ERROR:' "$tmp"/*.log; then exit 1; fi
cp "$tmp/verification.log" build/
if [[ -n ${ZERO_KEYSTORE:-} ]]; then
  cp "$tmp/$apk" "$tmp/$apk.sha256" build/
fi
