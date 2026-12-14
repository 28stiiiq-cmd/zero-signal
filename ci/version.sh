# Single source of truth for build names. Refuse mismatched export presets.
version=$(sed -n 's/^config\/version="\([0-9.]*\)"$/\1/p' project.godot)
code=$(sed -n 's/^version\/code=\([0-9]*\)$/\1/p' export_presets.cfg)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $code =~ ^[1-9][0-9]*$ ]]
apk="ZERO_SIGNAL_v$version.apk"
grep -Fxq "version/name=\"$version\"" export_presets.cfg
grep -Fxq "export_path=\"build/$apk\"" export_presets.cfg
