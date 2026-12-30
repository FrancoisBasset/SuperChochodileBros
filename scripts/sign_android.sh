#!/usr/bin/env bash
# Passwords are read by apksigner directly from the file, never passed on the command line.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${SCB_KEYSTORE:?Indiquez le fichier de signature (.p12 ou .jks)}"
: "${SCB_PASSWORD_FILE:?Indiquez le fichier privé contenant le mot de passe}"
alias_name=${SCB_KEY_ALIAS:-chochodile}
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
if [[ -n $sdk ]]; then
    export PATH="$sdk/build-tools/${SCB_BUILD_TOOLS:-36.0.0}:$PATH"
fi
apk=build/android/SuperChochodileBros.apk
source_apk=build/android/SuperChochodileBros-unsigned.apk
test -s "$source_apk"
zipalign -c -P 16 4 "$source_apk"
apksigner sign --ks "$SCB_KEYSTORE" --ks-key-alias "$alias_name" --ks-pass "file:$SCB_PASSWORD_FILE" \
    --out "$apk" "$source_apk"
apksigner verify --verbose --print-certs "$apk"
zipalign -c -P 16 4 "$apk"
python3 scripts/check_android.py "$apk"
