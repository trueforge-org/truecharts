---
name: test-container
description: Build, run and test a container image. Use to check a Dockerfile, bake file or compose setup.
argument-hint: "[app or directory]"
context: fork
agent: haiku-triage
---

# test-container

<setup>
Target: $ARGUMENTS (empty means what changed: `git status --short` and `git diff --name-only` against the default branch).

1. Read `AGENTS.md`, the files in `.claude/rules/` that match the target, and the CI workflow that runs these checks. Their commands, versions, flags and modes win over the steps below.
2. If the repository has no `Dockerfile`, bake file or compose file, report `NOT RUN (does not apply)` and stop.
</setup>

<steps>

Build one image at a time. Give images, containers and volumes a name ending in `-probe`, and remove only those.

1. Print the build plan: `docker buildx bake --print`, or `docker compose config --quiet`.
2. Build for the native platform.
3. Run with fresh, empty volumes. It passes when the container is still running after startup, the log shows it is ready and there is no fatal error.
4. The repository's test command, for example `forgetool containers test --image <image> --dir <app>`.
5. `docker rm -f` and `docker volume rm` your own containers and volumes, and `docker rmi` (without `-f`) the image you built unless the caller wants it. Never use a `prune` command.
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
