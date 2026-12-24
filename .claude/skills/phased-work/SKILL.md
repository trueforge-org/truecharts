---
name: phased-work
description: Use for work with several phases, parallel tasks or worktrees. Splits the work and overlaps testing with building.
---

# phased-work

<rule>
The main agent plans, coordinates and checks. Phases are built by agents, and testing overlaps with the next phase instead of blocking it.
</rule>

<phases>

1. Split the work into phases that each can be checked on their own. Note which depend on which.
2. Brief each agent with: the goal and what done looks like, the files, decisions already made, the check command and the worktree path.
3. Pick the agent: `sonnet-implementer` for code, `haiku-bulk-edit` for one exact change in many files, `haiku-test-scaffold` for repetitive tests, `haiku-docs` for plain docs.
4. When it reports, look at `git diff --stat` and the parts that matter. Then commit the phase.
</phases>

<worktrees>

- Make one with `git worktree add .claude/worktrees/<name> -b <branch> <start>`, from an explicit commit or branch. Do not use `isolation: worktree` when the work builds on unmerged commits: it starts from the default branch.
- Make sure `.claude/worktrees/` is ignored by git.
- A new worktree has no ignored files: install dependencies where needed.
- Parallel phases: split by files that do not overlap, one worktree each, and merge the branches back one at a time.
- Docker is shared between worktrees: give images, containers and ports names of their own.
- Remove a worktree when its work is merged or its test is done. Check `git status` in it first, and never force-remove one with work in it.
</worktrees>

<testing>

- Commit the finished phase, then test that commit in a detached worktree: `git worktree add --detach .claude/worktrees/test <sha>`. Edits for the next phase then cannot disturb the run.
- Start the test agent in the background and go on with the next phase.
- Run independent suites in parallel, but only one heavy suite or image build at a time per machine.
- On a failure, finish or set aside the current edit and fix the failure. Stop at once if the current phase builds on the broken part.
- Before the work is called done, the full suite passes on the final state.
</testing>

<pr_checks>
At the very end, wait for the checks of the PR. Checks can take a moment to appear after a push: confirm they belong to the pushed commit. Then run `gh pr checks <number> --watch` in the background with a time limit that fits how long CI takes there.
</pr_checks>
