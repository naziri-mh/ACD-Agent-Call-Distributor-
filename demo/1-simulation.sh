#!/usr/bin/env bash
# Week 1 + ACD Wave 1: runs the call-distribution simulation step by step.
#
# Shows: agents going online/offline, conversations queued and assigned (longest-idle first),
# a second message from C1 joining its active conversation (CONV-001, 2 messages),
# A5's conversation moving to the priority queue at shift end, and the final
# "assigned / completed" summary per agent.
#
# Usage: ./demo/1-simulation.sh            (DELAY_MS=400 by default)
#        DELAY_MS=0 ./demo/1-simulation.sh (no pauses between events)
source "$(dirname "$0")/common.sh"
require mvn

title "ACD simulation"
note "Watch for: 'Session: C1 için açık sohbet var' (one active conversation per customer)"
note "           'öncelikli kuyruğa aktarıldı' (shift end -> priority queue)"
note "           'Simülasyon Özeti' (assigned vs completed per agent)"
pause

mvn -q -B compile exec:java -Dacd.delayMs="${DELAY_MS:-400}"

ok "Simulation finished."
