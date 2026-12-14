#!/usr/bin/env bash
# Use only our two signed releases. Execute desktop Godot on their game assets.
set -euo pipefail
cd "$(dirname "$0")/.."
source ci/version.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tools="${ANDROID_HOME:?}/build-tools/34.0.0"
mkdir -p build/logs
previous=0
for action in create resume; do
  file=${1:?Supply the previous APK}
  if [[ $action == resume ]]; then file="build/$apk"; fi
  "$tools/apksigner" verify --print-certs "$file" | grep -Fx "Signer #1 certificate SHA-256 digest: $(cat ci/test-cert.sha256)" >/dev/null
  info=$("$tools/aapt" dump badging "$file")
  number=$(sed -n "s/^package: name='org.zerosignal.prototype' versionCode='\([0-9]*\)'.*/\1/p" <<< "$info")
  [[ $number =~ ^[0-9]+$ && $number -gt $previous ]]
  previous=$number
  unzip -q "$file" 'assets/*' -d "$tmp/$action"
  log="build/logs/upgrade-$action.log"
  if ! XDG_DATA_HOME="$tmp/profile" timeout 40 godot --headless --path "$tmp/$action/assets" --fixed-fps 60 --script "$PWD/ci/upgrade.gd" -- "$action" >"$log" 2>&1 || grep -q 'ERROR:' "$log"; then
    tail -20 "$log" >&2
    exit 1
  fi
  grep -E "^upgrade .* $action OK$" "$log"
done
