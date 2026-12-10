#!/usr/bin/env bash
# Week 4 (+ Week 5 build hook): runs all unit tests and shows the JaCoCo coverage result.
#
# Shows: Checkstyle (0 violations), test count per class, total tests,
# the JaCoCo coverage check against the 80% minimum, and the HTML coverage report.
#
# Usage: ./demo/2-tests-coverage.sh
source "$(dirname "$0")/common.sh"
require mvn

title "Unit tests and coverage"

step "Running: mvn clean verify (Checkstyle -> compile -> tests -> coverage check)"
pause
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
if mvn -B clean verify > "$LOG" 2>&1; then BUILD=0; else BUILD=$?; fi

step "Checkstyle"
grep -oE "You have [0-9]+ Checkstyle violations?" "$LOG" | head -1 || true

step "Tests per class"
grep -E "Tests run:.* -- in " "$LOG" | sed -E 's/^\[[A-Z]*\] //; s/, Time elapsed:.* -- in supportcenter\./  ← /' || true

step "Total"
grep -E "^\[[A-Z]+\] Tests run:" "$LOG" | tail -1 | sed 's/^\[[A-Z]*\] //' || true

step "Coverage (JaCoCo, Main and ConsoleLogging excluded)"
CSV="target/site/jacoco/jacoco.csv"
if [[ -f "$CSV" ]]; then
    awk -F, 'NR > 1 { im += $4; ic += $5; bm += $6; bc += $7; lm += $8; lc += $9 }
        END {
            printf "   Lines:        %5.1f%%  (%d of %d)\n", 100 * lc / (lm + lc), lc, lm + lc
            printf "   Instructions: %5.1f%%\n", 100 * ic / (im + ic)
            printf "   Branches:     %5.1f%%\n", 100 * bc / (bm + bc)
        }' "$CSV"
fi
grep -E "All coverage checks have been met|Rule violated" "$LOG" | sed 's/^\[[A-Z]*\] //' || true

if [[ "$BUILD" -eq 0 ]]; then
    ok "BUILD SUCCESS"
    open_in_browser "$REPO_ROOT/target/site/jacoco/index.html"
else
    fail "BUILD FAILURE — last lines of the log:"
    grep -E "\[ERROR\]" "$LOG" | head -15
    exit "$BUILD"
fi
