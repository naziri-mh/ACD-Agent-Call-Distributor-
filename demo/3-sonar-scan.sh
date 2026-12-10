#!/usr/bin/env bash
# Weeks 3 and 5: starts the local SonarQube, scans the project with the "supportcenter way"
# profile and prints the Quality Gate result with each condition.
#
# Needs: Docker with a container named "sonarqube" (created in Week 3),
#        a SonarQube token in the SONAR_TOKEN environment variable (never commit it).
#
# Usage: export SONAR_TOKEN=squ_...   (once per terminal)
#        ./demo/3-sonar-scan.sh
source "$(dirname "$0")/common.sh"
require mvn
require docker
require curl
require jq

SONAR_HOST="${SONAR_HOST:-http://localhost:9000}"
SONAR_CONTAINER="${SONAR_CONTAINER:-sonarqube}"
PROJECT_KEY="${SONAR_PROJECT_KEY:-supportcenter}"
SCANNER="org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382"

: "${SONAR_TOKEN:?Set SONAR_TOKEN first: export SONAR_TOKEN=squ_...}"

title "SonarQube scan and Quality Gate"

step "1/4 Starting SonarQube (docker start $SONAR_CONTAINER)"
docker start "$SONAR_CONTAINER" > /dev/null
for _ in $(seq 1 60); do
    STATUS="$(curl -s "$SONAR_HOST/api/system/status" | jq -r '.status' 2>/dev/null || true)"
    [[ "$STATUS" == "UP" ]] && break
    printf '   status: %s ... waiting\n' "${STATUS:-not reachable}"
    sleep 5
done
[[ "$STATUS" == "UP" ]] || { fail "SonarQube did not start. Check: docker logs $SONAR_CONTAINER"; exit 1; }
ok "SonarQube is UP"
pause

step "2/4 Build, tests and analysis (mvn clean verify sonar)"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
if ! mvn -B clean verify "$SCANNER:sonar" \
        -Dsonar.projectKey="$PROJECT_KEY" -Dsonar.host.url="$SONAR_HOST" -Dsonar.token="$SONAR_TOKEN" \
        > "$LOG" 2>&1; then
    fail "Build or analysis failed:"
    grep -E "\[ERROR\]" "$LOG" | head -15
    exit 1
fi
grep -E "^\[[A-Z]+\] Tests run:" "$LOG" | tail -1 | sed 's/^\[[A-Z]*\] //' || true
ok "Analysis uploaded"

step "3/4 Waiting for SonarQube to process the report"
TASK_URL="$(grep -E '^ceTaskUrl=' target/sonar/report-task.txt | cut -d= -f2-)"
for _ in $(seq 1 60); do
    TASK_STATUS="$(curl -s -u "$SONAR_TOKEN:" "$TASK_URL" | jq -r '.task.status')"
    [[ "$TASK_STATUS" == "SUCCESS" || "$TASK_STATUS" == "FAILED" || "$TASK_STATUS" == "CANCELED" ]] && break
    sleep 2
done
[[ "$TASK_STATUS" == "SUCCESS" ]] || { fail "Processing ended with status $TASK_STATUS"; exit 1; }
ok "Report processed"

step "4/4 Quality Gate"
GATE="$(curl -s -u "$SONAR_TOKEN:" "$SONAR_HOST/api/qualitygates/project_status?projectKey=$PROJECT_KEY")"
echo "$GATE" | jq -r '.projectStatus.conditions[] |
    "   \(if .status == "OK" then "✔" else "✘" end) \(.metricKey): \(.actualValue) (limit \(.comparator) \(.errorThreshold))"'
if [[ "$(echo "$GATE" | jq -r '.projectStatus.status')" == "OK" ]]; then
    ok "Quality Gate: PASSED"
else
    fail "Quality Gate: FAILED"
fi
open_in_browser "$SONAR_HOST/dashboard?id=$PROJECT_KEY"
