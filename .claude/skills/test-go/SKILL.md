---
name: test-go
description: Format, vet and test Go code. Use to run the checks of a Go module or package.
argument-hint: "[package or mode]"
context: fork
agent: haiku-triage
---

# test-go

<setup>
Target: $ARGUMENTS (empty means what changed: `git status --short` and `git diff --name-only` against the default branch).

1. Read `AGENTS.md`, the files in `.claude/rules/` that match the target, and the CI workflow that runs these checks. Their commands, versions, flags and modes win over the steps below.
2. If the repository has no `go.mod`, report `NOT RUN (does not apply)` and stop.
</setup>

<steps>

1. `gofmt -l .` prints nothing.
2. `go vet ./...`
3. `go test -race -count=1 ./...`, or only the target packages. Use `-timeout` when the suite is slow.
4. Extra modes the repository names: environment switches, a database server, integration flags, coverage thresholds. Skip one only when it cannot run here, and say so.
5. The linter CI uses, when it is installed.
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
