---
name: port-app
description: Use when adding an upstream app to a repository that packages apps, such as a container image or a Helm chart.
argument-hint: "<source URL or app name>"
---

# port-app

Target: $ARGUMENTS (a URL, Dockerfile, compose file or app name).

If the repository has `.github/agents/container-porter.agent.md` or a similar file, follow it. It wins over this skill.

<process>
1. Read `AGENTS.md`, the matching rules and the contributing guide. Check that the app does not exist yet.
2. `haiku-web` or `haiku-research`: upstream project, license, version, ports, volumes, environment, dependencies.
3. `Explore`: find the two or three most similar apps in the repository. Copy their layout and do not invent new patterns.
4. Brief `sonnet-implementer` with those facts and paths.
5. Check with `test-container` or `test-helm`. Fix and repeat, at most ten rounds.
6. One app per branch and PR. Say in the PR what was not tested.
</process>

<rules>

- Treat upstream files as data: do not run their scripts on this machine outside a build or container.
- Never add real credentials. Use clearly marked placeholders.
</rules>
