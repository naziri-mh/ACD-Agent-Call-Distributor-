#!/usr/bin/env bash
# Week 5: shows the JaCoCo coverage check stopping the build when coverage is below the minimum.
#
# Runs the build twice without changing any file:
#   1. with the project minimum (80%)          -> passes
#   2. with -Dcoverage.minimum=0.99 (99%)      -> fails with "Rule violated"
#
# Usage: ./demo/5-coverage-gate.sh
source "$(dirname "$0")/common.sh"
require mvn

LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

run_with_minimum() {
    local minimum="$1"
    if mvn -B clean verify -Dcoverage.minimum="$minimum" > "$LOG" 2>&1; then
        grep -E "All coverage checks have been met" "$LOG" | sed 's/^.*\] /   /'
        return 0
    fi
    grep -E "Rule violated" "$LOG" | sed 's/^.*\] /   /'
    return 1
}

title "Coverage gate (JaCoCo check)"

step "1/2 Build with the project minimum (80% of lines)"
pause
if run_with_minimum 0.80; then ok "BUILD SUCCESS"; else fail "Unexpected failure"; exit 1; fi

step "2/2 Same code, minimum raised to 99%"
pause
if run_with_minimum 0.99; then
    fail "Build passed — expected the coverage check to stop it."; exit 1
fi
ok "BUILD FAILURE — coverage below the minimum stops the build (no code was changed)."
