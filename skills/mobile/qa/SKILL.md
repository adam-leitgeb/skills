---
name: qa
description: QA what was just implemented by driving the app in iOS simulators and Android emulators through cheap sub-agents, then fix and retest. Invoked explicitly as /qa.
argument-hint: "<what to test, if not obvious from the session>"
disable-model-invocation: true
---

# QA the change

Test what was just implemented in the simulators of every platform it ships on, then fix
and retest.

1. Work out what to test from the argument, the session and the diff: the happy path, then
   the edge cases and error states worth checking.
2. Boot the simulators and install the app yourself.
3. Spawn subagents on the cheapest model the harness offers, one simulator each, in
   parallel. Checks that interfere through the backend (a shared account, data one changes
   and another reads) go to one subagent. Brief each fully: it sees nothing of this session.
4. Each clicks through its checks, iOS with `xcrun simctl` and `axe`, Android with `adb`,
   reading the screen from the accessibility tree rather than screenshots, and reports pass
   or fail with screenshots.
5. Verify each reported failure yourself before believing it. Fix the real ones and retest
   until it passes.
6. Shut down the simulators you started.
7. Report what passed, what you fixed and what you did not cover.
