#!/usr/bin/env bash
# Native test runner. For the graphics suite use a local display or xvfb-run.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
mkdir -p build/logs
touch build/.gdignore

run_test() {
    local label=$1 expected=$2 log result=0
    shift 2
    log="build/logs/$label.log"
    printf '→ %s\n' "$label"
    "$engine" "$@" >"$log" 2>&1 || result=$?
    if (( result != 0 )) || grep -Eq 'SCRIPT ERROR:|(^|[[:space:]])ERROR:|^FAIL |^RESUME FAIL |leaked at exit' "$log" ||
       { [[ -n $expected ]] && ! grep -Fq "$expected" "$log"; }; then
        cat "$log" >&2
        exit 1
    fi
    grep -E '^(GEOMETRY |CORE |SPRITES |CAMPAIGN |BRASIER |RECORDS |TREASURE |RESUME |WORKSHOP |INTERFACE |KINDS |VISUAL |INSTALLATION |COINS |TRAVERSAL |JOURNAL |COLLISIONS |DEVICE |PRACTICE |LESSONS )' "$log" || true
}

logic() {
    run_test geometry " checks, 0 problems" --headless -s tests/geometry.gd
    run_test core " checks, 0 problems" --headless -s tests/check_core.gd
    run_test sprites "SPRITES 100/100 starts" --headless -s tests/sprites.gd
    run_test assets "INSTALLATION OK" --headless -- --verify-installation
    run_test campaign "CAMPAIGN 100/100 won, 100 perfect" --headless -s tests/campaign.gd -- resume
    grep -q '^RESUME 325/325 checkpoints' build/logs/campaign.log
    run_test secret "CAMPAIGN 10/10 won, 10 perfect" --headless -s tests/campaign.gd -- azure resume
    run_test blaze "BRASIER 100/100 won, 100 perfect" --headless -s tests/campaign.gd -- blaze pace
    run_test records "RECORDS 200/200," --headless -s tests/records.gd
    run_test collisions "2125 extra runs," --headless -s tests/collisions.gd
    grep -q '^RESUME 35/35 checkpoints' build/logs/secret.log
}

display() {
    for size in 1280x720 1640x720 1024x768; do
        run_test "ui-$size" " checks, 0 problems" --audio-driver Dummy --resolution "$size" -s tests/interface.gd
    done
    run_test practice " checks, 0 problems" --audio-driver Dummy --resolution 960x540 -s tests/practice.gd
    run_test workshop "WORKSHOP OK" --audio-driver Dummy --resolution 1280x720 -s editor/workshop.gd -- --level 99 --smoke
    run_test visuals "100 levels, 0 problems" --audio-driver Dummy --resolution 768x432 -s tests/visual.gd -- --sweep --touch
    run_test traversal "TRAVERSAL 100/100," --audio-driver Dummy --resolution 960x540 -s tests/traversal.gd
}

coins() {
    run_test coins "COINS 11576/11576," --headless -s tests/coins.gd
}

devices() {
    for mode in keyboard joypad stick; do
        run_test "play-$mode" "TRAVERSAL 100/100," --audio-driver Dummy --resolution 960x540 -s tests/traversal.gd -- "--$mode"
        grep -q "^DEVICE $mode " "build/logs/play-$mode.log"
    done
}

case "${1:-all}" in
    all|ci|logic|display|coins|devices) ;;
    *) echo "Usage: $0 [all|ci|logic|display|coins|devices]" >&2; exit 2 ;;
esac
run_test import "" --headless --import
case "${1:-all}" in
    all) logic; display; coins ;;
    ci)
        # One import, separate profiles and independent logs. Wait for every
        # suite before the next build step, even if a sibling has failed.
        logic & a=$!
        coins & b=$!
        display & c=$!
        result=0
        for pid in "$a" "$b" "$c"; do
            wait "$pid" || result=1
        done
        exit "$result"
        ;;
    *) "$1" ;;
esac
