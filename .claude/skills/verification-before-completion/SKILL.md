---
name: verification-before-completion
description: Use before claiming work is done, fixed or passing, and before a final push or PR. Requires fresh proof from this session.
---

# verification-before-completion

<rule>
No completion claim without fresh evidence. If the proving command has not run after your last change, you may not say it passes. This covers synonyms and implications too: "done", "fixed", "should work", "looks good", "Great!".
</rule>

<process>
1. **Identify** the command that proves the claim. Take the exact command from the repository's `.claude/rules/`, README or CI workflow. Typical ones:
   - Helm charts: the chart's lint, template and unit tests (in TrueCharts, `./run_common_tests.sh` for the common library).
   - Container images: build the image and run its test or smoke check.
   - Go: `go build ./...` and `go test ./...`.
   - Docs and config: markdownlint, pre-commit, or the schema validator.
2. **Run** it in full through `haiku-triage`, with the exact command and directory. A short check on a single file may run directly.
3. **Read** the result: PASS, FAIL or NOT RUN, plus the failure count.
4. **Report** what the output shows. On a failure, give the actual state and the evidence. Name failures you did not cause as well.
5. Only then make the claim or open a PR as ready. When there is a PR, "done" also needs its checks to be green on the last commit.
</process>

<rules>

- A commit between phases may be made while its suite is still running (see `phased-work`), if you say so. It is not a claim that it passes.
- These do not count as proof: an earlier run, a partial run (one test passing is not the suite passing), "it should work", and a sub-agent's own success report. Check a sub-agent's actual diff (`git diff`) before relying on it.
- If the proving command cannot run here (missing tool, needs a cluster), say so plainly and say what you verified instead. Do not imply more.
- A fix in CI counts as verified only once the CI run on the pushed commit is green.
</rules>

<!-- Adapted from obra/superpowers (MIT) -->
