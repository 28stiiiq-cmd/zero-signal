#!/usr/bin/env bash
set -euo pipefail
source ci/version.sh
apk=${1:?Expected APK path}
tools="${ANDROID_HOME:?}/build-tools/34.0.0"
unzip -tq "$apk"
"$tools/zipalign" -c 4 "$apk"
"$tools/apksigner" verify --verbose --print-certs "$apk"
info=$("$tools/aapt" dump badging "$apk")
manifest=$("$tools/aapt" dump xmltree "$apk" AndroidManifest.xml)
grep -F "package: name='org.zerosignal.prototype' versionCode='$code' versionName='$version'" <<<"$info"
grep -F "launchable-activity: name='com.godot.game.GodotApp'" <<<"$info"
grep -Fx "native-code: 'arm64-v8a'" <<<"$info"
grep -E 'android:screenOrientation.*=\(type 0x10\)0x0$' <<<"$manifest"
if grep -Ei 'E: uses-permission|com\.google\.android\.gms|com\.google\.firebase|com\.android\.vending' <<<"$manifest"; then
  echo 'Unexpected permission or Google service dependency' >&2
  exit 1
fi
python3 - "$apk" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as apk:
    for name in ['episodes/ep01/street.gdc','assets/models/district.scn','assets/models/cab.scn','assets/models/skimmer.scn','assets/models/tram.scn','assets/models/drone.scn','assets/models/walker.scn','cinematics/prologue.gdc','cinematics/portrait.gdc','assets/models/tag.scn','assets/models/kai.scn','assets/models/studio.scn','assets/models/landing.scn','dialogues/ep01.json','localization/ui.json','assets/fonts/russoone.txt','assets/fonts/manrope.txt','project.binary', 'main.gdc', 'main.tscn.remap', 'GODOT-LICENSE.txt', 'GODOT-COPYRIGHT.txt']:
        assert apk.getinfo('assets/' + name).file_size > 0, name
    for asset in ["broadcast","soup","record","line","clinic","night","pickup","dock","alloy","lisa","level","metro","wave","avenue","shift"]:
        assert any(n.startswith("assets/.godot/imported/"+asset+".png-") and n.endswith(".ctex") for n in apk.namelist()),asset
    assert b'--use_apk_expansion' not in apk.read('assets/_cl_')
    for lib in ['libgodot_android.so', 'libc++_shared.so']:
        with apk.open('lib/arm64-v8a/' + lib) as f:
            header = f.read(20)
            assert header[:6] == b'\x7fELF\x02\x01' and header[18:20] == b'\xb7\x00', lib
    for name in apk.namelist():
        if name.endswith('.dex'):
            data = apk.read(name)
            assert b'Lcom/google/android/gms/' not in data and b'Lcom/google/firebase/' not in data, name
print('Game assets, AArch64 libraries and offline checks OK')
PY
(cd "$(dirname "$apk")" && sha256sum "$(basename "$apk")" | tee "$(basename "$apk").sha256")
