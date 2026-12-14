#!/usr/bin/env bash
# Install only the editor and Android templates. Check files on cache hits, too.
set -euo pipefail
repo=$(pwd)
dir="${RUNNER_TEMP:?}/godot-android"
dest="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.4.1.stable"
mkdir -p "$dir" "$dest"
cd "$dir"
if ! sha512sum --check --status "$repo/ci/installed.sha512" 2>/dev/null; then
  base=https://github.com/godotengine/godot-builds/releases/download/4.4.1-stable
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  (
    cd "$tmp"
    while read -r hash file; do
      curl --retry 3 -fsSL "$base/$file" -o "$file"
    done < "$repo/ci/godot.sha512"
    sha512sum -c "$repo/ci/godot.sha512"
    unzip -q Godot_v4.4.1-stable_linux.x86_64.zip
    install Godot_v4.4.1-stable_linux.x86_64 "$dir/godot"
    unzip -joq Godot_v4.4.1-stable_export_templates.tpz 'templates/android_*.apk' templates/version.txt -d "$dir"
  )
fi
sha512sum -c "$repo/ci/installed.sha512"
install -m 644 android_debug.apk android_release.apk version.txt "$dest/"
echo "$dir" >> "${GITHUB_PATH:?}"
