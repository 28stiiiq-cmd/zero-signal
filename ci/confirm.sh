#!/usr/bin/env bash
# Confirm actual public bytes, independently of release hosting.
set -euo pipefail
cd "$(dirname "$0")/.."
source ci/version.sh
url=${1:?Supply the public APK URL}
[[ "$url" == https://*/"$apk" ]]
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 --max-time 180 --proto '=https' "$url" -o "$tmp/$apk"
curl -fsSL --retry 3 --max-time 60 --proto '=https' "$url.sha256" -o "$tmp/$apk.sha256"
cmp "build/$apk" "$tmp/$apk"
cmp "build/$apk.sha256" "$tmp/$apk.sha256"
(cd "$tmp" && sha256sum -c "$apk.sha256")
bash ci/verify.sh "$tmp/$apk" > "$tmp/verification"
grep -Fx "Signer #1 certificate SHA-256 digest: $(cat ci/test-cert.sha256)" "$tmp/verification"
echo "Verified $url"
