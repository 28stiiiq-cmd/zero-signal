#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ci/version.sh
grep -Fxq 'textures/vram_compression/import_etc2_astc=true' project.godot
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p build/logs
if [[ -z ${ZERO_KEYSTORE:-} && ${CHECK_ONLY:-} != 1 ]]; then
  echo 'No signing key. Use CHECK_ONLY=1 for verification only.' >&2
  exit 1
fi
bash ci/check.sh all | tee "$tmp/report"
if ! timeout 240 godot --headless --export-debug Android "$tmp/export.apk" >build/logs/export.log 2>&1 || grep -q 'ERROR:' build/logs/export.log; then
  grep -m8 -A2 'ERROR:' build/logs/export.log || tail -25 build/logs/export.log
  exit 1
fi
signing=temporary
if [[ ${CHECK_ONLY:-} == 1 ]]; then
  mv "$tmp/export.apk" "$tmp/$apk"
else
  signer="$ANDROID_HOME/build-tools/34.0.0/apksigner"
  "$signer" sign --ks "$ZERO_KEYSTORE" --ks-key-alias zerosignal \
    --ks-pass "file:${ZERO_PASSWORD_FILE:?}" --out "$tmp/$apk" "$tmp/export.apk"
  "$signer" verify --print-certs "$tmp/$apk" | grep -Fx "Signer #1 certificate SHA-256 digest: $(cat ci/test-cert.sha256)"
  signing=pinned
fi
bash ci/verify.sh "$tmp/$apk" | tee "$tmp/verification.log"
unzip -q "$tmp/$apk" 'assets/*' -d "$tmp/unpacked"
bash ci/check.sh packaged "$tmp/unpacked/assets" | tee -a "$tmp/report"
{
  echo "## ZERO SIGNAL v$version ($code) · ARM64 · $signing"
  echo
  sed 's/^/- /' "$tmp/report"
  echo "- APK verification passed · $(stat -c %s "$tmp/$apk") bytes"
  echo "- SHA-256 $(cut -d' ' -f1 "$tmp/$apk.sha256")"
  echo "- Device testing pending"
} >build/report.md
cp "$tmp/verification.log" build/
if [[ $signing == pinned ]]; then
  cp "$tmp/$apk" "$tmp/$apk.sha256" build/
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then cat build/report.md >> "$GITHUB_STEP_SUMMARY"; fi
