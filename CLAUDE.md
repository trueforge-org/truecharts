# CLAUDE.md

Claude Code instructions shared across `trueforge-org`. This file is managed in `trueforge-org/.github` and copied to each repository daily, so change it there. The canonical, tool-agnostic instructions live in `AGENTS.md`, imported below, where the repository has one. Repository-specific rules live in `.claude/rules/`: Claude Code loads a rule when it works on files matching its `paths:` frontmatter, or always when it has none. Put them there, not in this file.

## Sub-Agent Delegation

These delegation rules are for the main agent. A subagent does its own task and does not pass it on.

You MUST use available sub-agents whenever their description matches
the requested task.

- Check available agents before performing specialized work.
- Delegate the task to the most relevant agent using the Agent tool.
- Do not perform the delegated work yourself.
- Pass all relevant context and requirements to the sub-agent.
- Wait for its result before responding.
- Preserve the sub-agent's output and instructions.
- If no suitable agent is available, proceed normally.
- If a requested agent cannot be invoked, tell the user.

For tasks involving multiple specialties, delegate to the relevant
agents. Use parallel execution when appropriate.

The main agent coordinates work; sub-agents perform their
respective specialties.

### General rules for agents

- Using agents is often preferred over doing the work yourself. Delegate work that splits into independent parts, is repetitive (many pages or files), or runs long (test runs, bulk edits, reviews), and run independent agents in parallel.
- Before you use a general-purpose agent (`general-purpose` or `claude`), evaluate whether a more specific agent fits the task, for example `haiku-git` for noisy git and GitHub output, `haiku-docs` for docs and example files, `haiku-triage` for test, lint and build runs, `haiku-test-scaffold` for new unit tests, `haiku-bulk-edit` for one mechanical change in many files, `haiku-drafter` for commit and PR text, `haiku-lookup` for quick read-only questions, `sonnet-implementer` for a phase of code work, `Explore` for searching and `Plan` for designing. Use a general-purpose agent only when none of them fits.
- Never start `general-purpose` or `claude` without setting `model`. Use `haiku` for mechanical, fetch and classify work and `sonnet` for implementing and fixing. Inherit the main model only when the work needs it, and say why.
- Test, lint, validation and build runs go to `haiku-triage`. This is automatic: start the agent yourself, without waiting for the user to ask. It covers test suites, lint and validation scripts, image and binary builds, and `pre-commit` and `markdownlint` over many files. Do not run these yourself in Bash, not even in the background, because the log fills your context. Give the agent the exact command and the directory, and tell it not to fix anything. Fix the failures it reports yourself, or with another agent, and run it again. Only a quick check on one file, or a command with short output, may be run directly. If the agent can not be started (for example a usage limit), tell the user and then run the command yourself.
- Check the result of an agent before you rely on it. Agents can be wrong or can go beyond their task.

## Phased work

In work with several phases, each phase goes to `sonnet-implementer`, or to a Haiku agent when it is mechanical. The main agent plans, checks the diff and decides. A change of about one or two files stays in the main agent. Load the `phased-work` skill before you start.

## Git and GitHub output

CI checks and logs, long history, large diffs and lists of PRs, issues or runs go to `haiku-git`. Short commands run directly, but quietly:

- `git status --short`, `git log --oneline -n <N>`, `git diff --stat` before a full diff, `-q` on fetch, pull, push, commit and checkout.
- `gh ... --json <fields> --jq <filter>` with a `--limit`, never a raw `gh api` reply.
- Do not hide errors: no `2>/dev/null`, and check the exit code.

## Testing

- To run checks, use the matching skill (`test-go`, `test-helm`, `test-container`, `test-web` or `validate-config`) instead of working out the commands.
- Testing must not delay the work needlessly. Run suites in the background while the next phase is being built, or once at the end.
- Wait for a result only when the next phase depends on it, or before something hard to undo.
- A focused test of the code you are changing may still run directly.
- The full suite must pass on the final state before work is called done or a PR is marked ready.
- A stricter repository rule wins, such as a fixed build, run and test order.

## Worktrees

Use a git worktree whenever two tasks would otherwise touch the same checkout: phases or PRs built in parallel, a test run on a finished phase while the next one is edited, or work on another branch while the checkout has uncommitted work. Skip it for read-only work, for small changes made one after another, and where setting it up costs more than it saves. The `phased-work` skill says how.

## Pull request checks

When all the work and local testing is done and the PR is up, wait for its checks before calling the work finished.

- Do it once, at the end, not after every push along the way. Wait in the background, and go on with other work if there is any.
- Fix real failures, push and wait again (see the `fix-pr-checks` skill). Report infrastructure noise. After three failed rounds, stop and report.
- Do not wait for checks that only a person can clear, such as `license/cla` or a review. Name them in your report.
- Never merge unless asked.

@AGENTS.md
