# Demo kit

One command per topic, so every week's work can be shown live at any time.
Each script explains what to watch for, pauses between steps (press Enter), and puts back
everything it changes — the repository is left exactly as it was.

| # | Script | Week | Shows | Takes |
|---|---|---|---|---|
| 1 | `./demo/1-simulation.sh` | 1 + ACD Wave 1 | The call-distribution simulation step by step: queueing, longest-idle assignment, one active conversation per customer, shift end → priority queue, assigned/completed summary | ~15 s |
| 2 | `./demo/2-tests-coverage.sh` | 4 | All unit tests (36), Checkstyle result, line/branch coverage, opens the JaCoCo HTML report | ~15 s |
| 3 | `./demo/3-sonar-scan.sh` | 3 + 5 | Starts SonarQube, scans with the `supportcenter way` profile, prints every Quality Gate condition and PASSED/FAILED, opens the dashboard | 1–3 min |
| 4 | `./demo/4-checkstyle-catches.sh` | 5 | A star import is added → `mvn validate` fails in seconds with `AvoidStarImport` → file restored → passes | ~10 s |
| 5 | `./demo/5-coverage-gate.sh` | 5 | Same code built with the 80% minimum (passes) and with 99% (fails with `Rule violated`) | ~30 s |
| 6 | `./demo/6-pre-commit-blocks.sh` | 5 | A rule-breaking change is staged → `git commit` is refused by the pre-commit hook → nothing is committed | ~15 s |

Weeks 2 and 6–7 (CI, Test Fail loop, ClickUp status sync) are shown live with the
[clickup-ci-demo](https://github.com/naziri-mh/clickup-ci-demo) project: drag a ClickUp card to TEST and
watch GitHub Actions run the tests and move the card.

## Before a demo

| Needed for | Check |
|---|---|
| all | `java -version` → 21, `mvn -version` works, you are on an up-to-date `main` (`git switch main && git pull`) |
| 3 | Docker running, container `sonarqube` exists (`docker ps -a`), `export SONAR_TOKEN=squ_...` in this terminal |
| 6 | Hook enabled once per clone: `git config core.hooksPath .githooks`; no staged changes |

Run without pauses (for example to check that everything works): `DEMO_NO_PAUSE=1 ./demo/4-checkstyle-catches.sh`

## What each script changes

| Script | Changes | Restored |
|---|---|---|
| 1, 2, 3, 5 | Only `target/` (build output, ignored by Git) | – |
| 4 | Adds one import line to `SimulationClock.java` for a few seconds | Always, also on Ctrl+C or error |
| 6 | Adds the same line and stages it | Always; if a commit ever went through, it is undone with `git reset --soft` |

## Settings used by the scripts

| Variable | Default | Used by |
|---|---|---|
| `DELAY_MS` | `400` | 1 – pause between simulation events |
| `SONAR_HOST` | `http://localhost:9000` | 3 |
| `SONAR_CONTAINER` | `sonarqube` | 3 |
| `SONAR_PROJECT_KEY` | `supportcenter` | 3 |
| `coverage.minimum` (Maven property in `pom.xml`) | `0.80` | 5, and every `mvn verify` |
