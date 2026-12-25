---
name: validate-config
description: Validate config files such as Kubernetes manifests, Renovate presets, JSON and YAML. Use after editing them.
argument-hint: "[files or directory]"
context: fork
agent: haiku-triage
---

# validate-config

<setup>
Target: $ARGUMENTS (empty means what changed: `git status --short` and `git diff --name-only` against the default branch).

1. Read `AGENTS.md`, the files in `.claude/rules/` that match the target, and the CI workflow that runs these checks. Their commands, versions, flags and modes win over the steps below.
2. If the repository has no config files that a validator covers, report `NOT RUN (does not apply)` and stop.
</setup>

<steps>

Run each validator that fits the changed files. They are independent: run all of them and report all failures.

- Kubernetes manifests: the repository's script, or `kubeconform` and `kustomize build`.
- Renovate config: `npx --yes --package renovate -- renovate-config-validator --strict <files>`.
- GitHub workflows: `actionlint` when installed.
- JSON and YAML with a schema: validate against that schema. Without one, check that they parse.
- Shell scripts: `shellcheck`. Dockerfiles: `hadolint`.
- Always: `pre-commit run --files <changed files>` when the repository configures it.

Never decrypt secret files or print their content.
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
