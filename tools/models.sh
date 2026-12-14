#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-all}" in
  tag) assets=(tag) ;;
  kai) assets=(kai) ;;
  rooms) assets=(studio landing) ;;
  street) assets=(district cab skimmer drone tram walker) ;;
  all) assets=(kai studio landing tag district cab skimmer drone tram walker) ;;
  *) exit 2 ;;
esac
for asset in "${assets[@]}"; do
  case "$asset" in
    kai) python3 tools/kai.py ;;
    district) python3 tools/block07.py ;;
    studio) python3 tools/interiors.py ;;
    tag) blender -b --factory-startup --python-exit-code 1 --python tools/tag.py ;;
  esac
done
godot --headless --script tools/pack.gd -- "${assets[@]}"
