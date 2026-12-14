#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:-auto}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [[ $mode == auto ]]; then
  git diff --name-only "${2:-HEAD}" -- > "$tmp/changes"
  git ls-files --others --exclude-standard >> "$tmp/changes"
  mode=none
  while read -r path; do
    case "$path" in
      *.md|docs/*) continue ;;
      ui/*|assets/fonts/*) group=ui ;;
      characters/*|episodes/*|shaders/*|assets/models/*|cinematics/*) group=smoke ;;
      *) group=all ;;
    esac
    if [[ $mode != none && $mode != "$group" ]]; then mode=all; break; fi
    mode=$group
  done < "$tmp/changes"
  if [[ $mode == none ]]; then echo "No runtime changes against ${2:-HEAD}"; exit; fi
fi
case "$mode" in
  all) tests=(state_test layout_test smoke) ;;
  ui) tests=(layout_test smoke) ;;
  state|layout) tests=("${mode}_test") ;;
  smoke) tests=(smoke) ;;
  packaged) tests=(smoke) ;;
  *) echo "Use auto [base], all, ui, state, layout or smoke" >&2; exit 2 ;;
esac
mkdir -p build/logs
touch build/.gdignore
run_step() {
  local name=$1 log=build/logs/$1.log
  shift
  if ! "$@" >"$log" 2>&1 || grep -q 'ERROR:' "$log"; then
    echo "$name failed ($log)" >&2
    grep -m8 -A2 'ERROR:' "$log" >&2 || tail -24 "$log" >&2
    return 1
  fi
}
godot --version | grep -q '^4\.4\.1\.stable'
path=.
if [[ $mode == packaged ]]; then
  path=${2:?Missing unzipped assets}
elif [[ $mode == all || ! -e .godot/zero-import || ! -e .godot/global_script_class_cache.cfg ]] ||
    find assets project.godot signal*.svg -type f -newer .godot/zero-import -print -quit | grep -q .; then
  run_step import timeout 150 godot --headless --import
  touch .godot/zero-import
  echo 'Godot 4.4.1 import OK'
fi
for test in "${tests[@]}"; do
  name=$test
  if [[ $mode == packaged ]]; then name=packaged; fi
  run_step "$name" env XDG_DATA_HOME="$tmp/$name" timeout 45 godot --headless --path "$path" --fixed-fps 60 --script "$PWD/ci/$test.gd"
  grep -Fxq "ZERO SIGNAL ${test%_test} OK" "build/logs/$name.log" || { tail -12 "build/logs/$name.log"; exit 1; }
  echo "$name OK"
done
