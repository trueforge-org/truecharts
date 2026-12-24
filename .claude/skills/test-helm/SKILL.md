---
name: test-helm
description: Lint, render and unit test Helm charts. Use to check a chart or a library chart.
argument-hint: "[chart or test area]"
context: fork
agent: haiku-triage
---

# test-helm

<setup>
Target: $ARGUMENTS (empty means what changed: `git status --short` and `git diff --name-only` against the default branch).

1. Read `AGENTS.md`, the files in `.claude/rules/` that match the target, and the CI workflow that runs these checks. Their commands, versions, flags and modes win over the steps below.
2. If the repository has no `Chart.yaml`, report `NOT RUN (does not apply)` and stop.
</setup>

<steps>

Work in a copy from `mktemp -d`, so that no dependencies or lock files end up in the repository. If the repository has a test script, use it instead of steps 3 to 6 where it covers them.

1. Copy the chart, with the local charts it depends on, into the scratch directory.
2. `helm dependency build <chart>`. Retry once on a registry network error.
3. `helm lint --strict <chart>`
4. `helm template test <chart>`, then once per `ci/*values.yaml` file.
5. `helm unittest <chart>` when it has test suites.
6. The repository's schema, lint and version checks.

Installing into a cluster is left to CI, unless a cluster is available and the caller asks for it.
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
