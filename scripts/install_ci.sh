#!/usr/bin/env bash
# Install the verified Linux release and the native export templates for a CI runner.
set -euo pipefail
version=4.7.2-stable
base="https://github.com/godotengine/godot-builds/releases/download/$version"
bin="Godot_v${version}_linux.x86_64.zip"
tpz="Godot_v${version}_export_templates.tpz"
prefix="${RUNNER_TEMP:-/tmp}/scb-engine"
templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable"
mkdir -p "$templates" "$prefix"
cd "$prefix"
curl --fail --location --retry 4 -o "$bin" "$base/$bin"
curl --fail --location --retry 4 -o "$tpz" "$base/$tpz"
sha512sum --check <<EOF
9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65  $bin
ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079  $tpz
EOF
unzip -o -q "$bin"
mv "${bin%.zip}" godot
chmod +x godot
unzip -o -q -j "$tpz" templates/version.txt templates/{linux_debug.x86_64,linux_release.x86_64,ios.zip} \
    'templates/windows_*_x86_64*.exe' templates/{android_source.zip,android_debug.apk,android_release.apk} -d "$templates"
if [[ -n ${GITHUB_PATH:-} ]]; then echo "$prefix" >> "$GITHUB_PATH"; fi
./godot --version
