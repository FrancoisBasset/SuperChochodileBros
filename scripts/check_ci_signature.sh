#!/usr/bin/env bash
# Integration check only. This key is destroyed after the job and never used for a release.
set -euo pipefail
cd "$(dirname "$0")/.."
tempdir=$(mktemp -d)
trap 'rm -rf -- "$tempdir"' EXIT
export SCB_KEYSTORE="$tempdir/test.p12" SCB_PASSWORD_FILE="$tempdir/password.txt"
umask 077
openssl rand -hex 32 > "$SCB_PASSWORD_FILE"
keytool -genkeypair -storetype PKCS12 -keystore "$SCB_KEYSTORE" -alias chochodile \
    -storepass:file "$SCB_PASSWORD_FILE" -keyalg RSA -keysize 3072 -validity 10 \
    -dname "CN=Super Chochodile Bros CI, O=Test"
bash scripts/sign_android.sh
