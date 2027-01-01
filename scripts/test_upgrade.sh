#!/usr/bin/env bash
# Check the actual results of playing the archived release, without a network
# connection and in a new directory. Neither build opens a player's profile.
set -euo pipefail
cd "$(dirname "$0")/.."
base=069a0e678d434f5441f432b9902cc19bb737dabc
engine=${GODOT:-godot}
if ! git cat-file -e "$base^{commit}" 2>/dev/null; then
    echo "La révision 1.0.1 est absente. Lancez git fetch origin tag v1.0.1 puis relancez le test." >&2
    exit 2
fi
mkdir -p build/logs
touch build/.gdignore
tmp=$(mktemp -d "$PWD/build/migration-XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/old" "$tmp/profiles"
git archive "$base" | tar -xf - -C "$tmp/old"
export SCB_UPGRADE="$tmp/profiles"
verify() {
    local edition=$1 root=$2 action=$3 log result=0
    log=build/logs/"upgrade-$edition.log"
    "$engine" --path "$root" --headless --import >"$log" 2>&1 || result=$?
    "$engine" --path "$root" --headless -s "$PWD/tests/migration.gd" -- "$action" >>"$log" 2>&1 || result=$?
    if (( result != 0 )) || grep -Eq 'SCRIPT ERROR:|(^|[[:space:]])ERROR:|^FAIL |leaked at exit' "$log" ||
       ! grep -Eq "^MIGRATION $action 325/325 checkpoints, [1-9][0-9]* ticks, 0 problems" "$log"; then
        tail -n 36 "$log" >&2
        exit 1
    fi
    grep -E '^(MIGRATION |LEGACY )' "$log"
}
verify 101 "$tmp/old" write
verify current "$PWD" read
