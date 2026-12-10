#!/usr/bin/env bash
# Week 5: shows Checkstyle stopping the build when the code breaks a style rule.
#
# Adds a star import ("import java.util.*;") to SimulationClock.java for a moment,
# runs the validate phase (fails with AvoidStarImport), then puts the file back
# and runs it again (0 violations). The file is always restored, even on Ctrl+C.
#
# Usage: ./demo/4-checkstyle-catches.sh
source "$(dirname "$0")/common.sh"
require mvn

TARGET="src/main/java/supportcenter/SimulationClock.java"
BACKUP="$(mktemp)"
LOG="$(mktemp)"
cp "$TARGET" "$BACKUP"
restore() { cp "$BACKUP" "$TARGET"; }
trap 'restore; rm -f "$BACKUP" "$LOG"' EXIT

title "Checkstyle catches a rule violation"

step "1/3 Breaking a rule: adding 'import java.util.*;' to $TARGET"
sed -i 's/^package supportcenter;$/package supportcenter;\nimport java.util.*;/' "$TARGET"
head -3 "$TARGET" | sed 's/^/   /'
pause

step "2/3 mvn validate (Checkstyle runs first, before compile and tests)"
START=$(date +%s)
if mvn -B validate > "$LOG" 2>&1; then
    fail "Build passed — expected Checkstyle to stop it."
    exit 1
fi
grep -E "\[WARN\]" "$LOG" | sed -E 's#^.*/(src/[^:]+)#   \1#'
grep -oE "You have [0-9]+ Checkstyle violations?" "$LOG" | head -1 | sed 's/^/   /'
ok "BUILD FAILURE after $(( $(date +%s) - START )) s — the bad code never reached compile or tests."
pause

step "3/3 Restoring the file and validating again"
restore
if mvn -B validate > "$LOG" 2>&1; then
    grep -oE "You have [0-9]+ Checkstyle violations?" "$LOG" | head -1 | sed 's/^/   /'
    ok "BUILD SUCCESS — clean code passes."
else
    fail "Validate still fails after restore:"; grep -E "\[WARN\]|\[ERROR\]" "$LOG" | head; exit 1
fi
