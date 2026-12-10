#!/usr/bin/env bash
# Week 5: shows the pre-commit hook refusing a commit that breaks a rule.
#
# Adds a star import to SimulationClock.java, stages it and tries "git commit".
# The hook runs mvn verify, finds the violation and cancels the commit.
# Afterwards the file and the staging area are put back exactly as they were.
#
# Needs the hook to be enabled once per clone:
#   git config core.hooksPath .githooks
#
# Usage: ./demo/6-pre-commit-blocks.sh
source "$(dirname "$0")/common.sh"
require git
require mvn

TARGET="src/main/java/supportcenter/SimulationClock.java"

# Safety checks: the demo must never create a real commit or touch other work.
if [[ "$(git config core.hooksPath || true)" != ".githooks" || ! -x .githooks/pre-commit ]]; then
    fail "The pre-commit hook is not enabled. Run once:  git config core.hooksPath .githooks"
    exit 1
fi
if ! git diff --cached --quiet; then
    fail "There are staged changes. Commit or unstage them first (git restore --staged .)."
    exit 1
fi
if ! git diff --quiet -- "$TARGET"; then
    fail "$TARGET has uncommitted changes. Commit or discard them first."
    exit 1
fi

HEAD_BEFORE="$(git rev-parse HEAD)"
cleanup() {
    # If a commit slipped through anyway, undo it (keeps history as it was).
    if [[ "$(git rev-parse HEAD)" != "$HEAD_BEFORE" ]]; then
        git reset --soft "$HEAD_BEFORE"
    fi
    git restore --staged "$TARGET" 2> /dev/null || true
    git restore "$TARGET"
}
trap cleanup EXIT

title "Pre-commit hook blocks a bad commit"

step "1/2 Breaking a rule and staging it"
sed -i 's/^package supportcenter;$/package supportcenter;\nimport java.util.*;/' "$TARGET"
git add "$TARGET"
git status --short | sed 's/^/   /'
pause

step "2/2 git commit -m \"demo: this commit should be blocked\""
set +e
git commit -m "demo: this commit should be blocked" 2>&1 | sed 's/^/   /'
COMMIT_STATUS="${PIPESTATUS[0]}"
set -e
if [[ "$COMMIT_STATUS" -eq 0 ]]; then
    fail "The commit went through — the hook did not stop it (it will be undone now)."
    exit 1
fi

if [[ "$(git rev-parse HEAD)" == "$HEAD_BEFORE" ]]; then
    ok "Commit cancelled: HEAD is still $(git log --oneline -1)"
fi
note "The file and the staging area are now restored."
