---
name: test-web
description: Type check and build a website or Node package. Use to check a site before a PR.
argument-hint: "[site or package]"
context: fork
agent: haiku-triage
---

# test-web

<setup>
Target: $ARGUMENTS (empty means what changed: `git status --short` and `git diff --name-only` against the default branch).

1. Read `AGENTS.md`, the files in `.claude/rules/` that match the target, and the CI workflow that runs these checks. Their commands, versions, flags and modes win over the steps below.
2. If the repository has no `package.json`, report `NOT RUN (does not apply)` and stop.
</setup>

<steps>

1. `npm ci` when `node_modules` is missing. `npm install` can rewrite the lock file.
2. Find the sites or packages the change touches. A change in shared code touches all of them.
3. For each: its check script (`check`, `check:<name>`, `typecheck` or `lint`).
4. For each: its build script, one at a time, because builds use a lot of memory.
5. Its test script, when there is one.

Do not start a dev server.
</steps>

<rules>

- Run the steps in order and stop at the first that fails, unless the steps are independent.
- Never fix, edit or weaken anything.
- Send long output to a file and read only the failures.
- Remove only what this run created, and leave `git status` as you found it.
- A missing tool or a denied command is `NOT RUN` for that step, not `PASS` or `FAIL`. Do not retry a denied command.
</rules>

<output>
`PASS`, `FAIL (N)` or `NOT RUN (reason)`; then each step with its result, the failures with `file:line` and first error line, and the log path.
</output>
