#!/usr/bin/env bash
# Export release binaries. No persistent Godot settings or signing files are edited.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
mkdir -p build/{logs,android,linux,windows}
touch build/.gdignore
if [[ $# == 0 ]]; then set -- Android Linux Windows iOS; fi
if [[ ! -e .godot/global_script_class_cache.cfg ]]; then
    "$engine" --headless --import >build/logs/import.log 2>&1
    if grep -q 'ERROR:' build/logs/import.log; then cat build/logs/import.log >&2; exit 1; fi
fi

android_config() {
    # Linux CI and local Android exports use a private, disposable configuration.
    if [[ $(uname -s) != Linux || -z ${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}} || -z ${JAVA_HOME:-} ]]; then return; fi
    local sdk=${ANDROID_HOME:-$ANDROID_SDK_ROOT}
    export XDG_CONFIG_HOME="$PWD/build/godot-config"
    mkdir -p "$XDG_CONFIG_HOME/godot"
    python3 - "$sdk" "$JAVA_HOME" "$XDG_CONFIG_HOME/godot/editor_settings-4.7.tres" <<'PY'
import json
import sys
from pathlib import Path

sdk, jdk, out = (Path(arg).resolve() for arg in sys.argv[1:])
if not (sdk / "platform-tools/adb").is_file() or not (jdk / "bin/java").is_file():
    sys.exit("Vérifiez ANDROID_HOME et JAVA_HOME")
settings = '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n'
settings += "export/android/android_sdk_path = " + json.dumps(str(sdk)) + "\n"
settings += "export/android/java_sdk_path = " + json.dumps(str(jdk)) + "\n"
settings += "export/android/shutdown_adb_on_exit = false\n"
out.write_text(settings, encoding="utf-8")
PY
}

for platform in "$@"; do
    case "$platform" in
        Linux) file=build/linux/SuperChochodileBros.x86_64 ;;
        Windows) file=build/windows/SuperChochodileBros.exe ;;
        Android) file=build/android/SuperChochodileBros-unsigned.apk ;;
        iOS)
            file=build/ios/SuperChochodileBros.xcodeproj/project.pbxproj
            # Preserve a previous export, including any Xcode-local changes.
            if [[ -d build/ios && -n $(ls -A build/ios) ]]; then
                prev=$(mktemp -d build/ios-previous-XXXXXXXX)
                mv build/ios "$prev/project"
                printf 'Projet Xcode précédent conservé dans %s/project\n' "$prev"
            fi
            mkdir -p build/ios
            ;;
        *) echo "Usage: $0 [Android|Linux|Windows|iOS] ..." >&2; exit 2 ;;
    esac
    log="build/logs/export-$platform.log"
    printf '→ Export %s\n' "$platform"
    result=0
    (
        if [[ $platform == Android ]]; then android_config || exit 1; fi
        "$engine" --headless --export-release "$platform"
    ) > "$log" 2>&1 || result=$?
    if (( result != 0 )) || grep -Eq 'SCRIPT ERROR:|(^|[[:space:]])ERROR:' "$log" || [[ ! -s $file ]]; then
        tail -n 50 "$log" >&2
        exit 1
    fi
    if [[ $platform == iOS ]]; then
        python3 scripts/prepare_ios.py build/ios
    elif [[ $platform == Windows ]]; then
        test -s build/windows/SuperChochodileBros.pck
    fi
    ls -lh "$file"
done
