---
name: systematic-debugging
description: Use for any bug, test or CI failure, broken chart render, failing image build or unexpected behaviour, before proposing a fix.
---

# systematic-debugging

<rule>
No fix without root cause. Finish phase 1 before you propose any change. A fix that only removes the symptom counts as a failure.
</rule>

<process>
1. **Root cause.** Read the whole error and stack trace. Reproduce the failure; if you cannot, gather more data instead of guessing. Check recent changes: `git log`, dependency and Renovate bumps, values and config. With several components (chart → manifest → pod → container), check each boundary and find where the bad value first appears, then trace it back to its source.
2. **Compare.** Find a working example: another chart, the previous image tag, the last green commit. Read it completely and list every difference.
3. **Hypothesis.** State one: "X is the cause because Y". Test it with the smallest possible change, one variable at a time. If it fails, form a new hypothesis; do not stack fixes. If you do not understand something, say so and ask.
4. **Fix.** Write a failing test first (see `test-driven-development`). Then make one fix, with no "while I'm here" changes, and verify it (see `verification-before-completion`).
</process>

<hints>

- Charts: render with `helm template` using the failing values, and diff it against a working render or the previous version.
- Runtime: check the pod events, `kubectl describe` and the logs, including `--previous` for crash loops.
- Images: check the entrypoint, user/UID, env, file permissions and the base image tag change.
- Go: `go test -run '^TestName$' -v ./pkg/...` to isolate a single test.
- CI: have `haiku-git` read the log, starting at the first failing step, not the last one. Have `haiku-triage` run long commands.
</hints>

<stop>

- When you catch yourself thinking "quick fix for now", "just try X", or "one more attempt", go back to phase 1.
- After 3 failed fixes, stop. Repeated failure points to a wrong design or wrong assumption: tell the user what you tried and what you learned, and discuss it before you attempt a 4th fix.
- A cause that is truly external (upstream outage, flaky timing): record what you checked, add handling (a retry, a timeout, a clearer error), and say that is what you did.
</stop>

<!-- Adapted from obra/superpowers (MIT) -->
