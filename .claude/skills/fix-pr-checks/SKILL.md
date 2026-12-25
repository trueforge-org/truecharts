---
name: fix-pr-checks
description: Use when checks on a pull request fail. Sorts the failures, fixes the real ones and waits for CI again.
argument-hint: "[PR number or URL]"
---

# fix-pr-checks

Target: $ARGUMENTS (empty means the PR of the current branch).

If the repository has `.github/agents/pr-fix.agent.md` or a similar file, its rules apply too.

<process>
1. `haiku-git`: list the failed checks, read their logs and sort them into real, infra or unclear.
2. Infra failures: record them. Rerun them only when the user asks.
3. Get the PR branch in a worktree when the checkout has other work (see `phased-work`). Confirm that `HEAD` is the head commit of the PR.
4. For each real failure: reproduce it with the matching test skill, find the cause (`systematic-debugging`), and fix it with `sonnet-implementer`. One commit per cause.
5. Run the test skill again, push, and wait for the checks of the new commit.
6. After three rounds on the same failure, stop.
</process>

<rules>

- Fix only what the PR touches. Report failures that also happen on the base branch.
- No force push, no amending pushed commits, no rebase, merge, close or review without being asked.
- Never weaken a test to make a check pass.
</rules>

<output>
A table of `check | result | commit or reason`, and what is left for a person.
</output>
