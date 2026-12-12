# Copilot instructions for TrueCharts

This is a condensed summary. The full, canonical instructions are in [`AGENTS.md`](../AGENTS.md). Area-specific rules are in [`.github/instructions/charts*.instructions.md`](instructions/) for app charts and [`.github/instructions/common-library*.instructions.md`](instructions/) for the `common` library and `common-test` (one file per area). The HelmRelease schema template `templates/helm-release.schema.json.tpl` has its own file, [`helm-release-schema.instructions.md`](instructions/helm-release-schema.instructions.md). Keep this file in sync with them.

## Repository

- This repository contains Helm charts under `charts/`:
  - `charts/stable/<chart>` and `charts/incubator/<chart>`: ~800 app charts
  - `charts/library/common`: the shared library chart (`tc.v1.common.*` templates)
  - `charts/library/common-test`: the library's helm-unittest harness
- App charts are thin wrappers: `templates/common.yaml` includes `tc.v1.common.loader.all`, and all configuration lives in `values.yaml` using keys that `common` understands.

## Rules

- Run every shell command in the background (asynchronous mode) so it does not block the agent's main runner.
- Keep changes minimal and scoped to the requested chart or library component.
- When a PR targets `master` and changes chart files (other than files in the chart's `docs/` folder), bump that chart's `version` in its `Chart.yaml`. CI fails without the bump. Don't bump in PRs into other branches. Use SemVer:
  - **major** for breaking changes (`BREAKING CHANGE(<chart>): ...`)
  - **minor** for features or minor app upgrades (`feat(<chart>): ...`)
  - **patch** for fixes, patch upgrades and digests (`fix(<chart>): ...` / `chore(<chart>): ...`)
- New app charts start in `charts/incubator/` at `version: 0.1.0`; never add one under `charts/stable/` or at `1.0.0`. Moving a chart to `stable` is a separate PR after an install test, with a major bump to `1.0.0`.
- Don't manually alter chart READMEs, changelogs, `.helmignore` or icons; they are generated.
- Don't hand-edit the `Chart.yaml` fields managed by `forgetool`: helm/kube version annotations, `kubeVersion`, `maintainers`, `home`, `icon`, `sources` and `appVersion`.
- Pin images as `tag: <version>@sha256:<digest>`. Renovate handles image, digest and `common` dependency updates.
- `common` (`oci://oci.trueforge.org/truecharts`) is the only chart dependency. Databases and caches use `dependencies.postgresql` (CloudNativePG by default), `dependencies.valkey`, `dependencies.mariadb`, `dependencies.mongodb`, `dependencies.clickhouse` or `dependencies.memcached` (all predefined in common's `values.yaml`; the legacy root keys like `redis` and `cnpg` fail rendering) in `values.yaml`, not Helm subcharts. Don't commit `charts/` dependency folders, `Chart.lock` or `__snapshot__/`.
- Chart values must be valid for the `common` values schema (`charts/library/common/values.schema.json`).
- The committed `values.schema.json` of a chart only has a file `$ref` to the `common` schema. Run `.github/scripts/embed_common_schema.sh <chart>` before `helm lint` or `helm template`, and never commit the result.
- Every `values.yaml` and `ci/*-values.yaml` starts with `# yaml-language-server: $schema=./values.schema.json` on the first line.
- Enable `dependencies.postgresql` when the app supports PostgreSQL, `dependencies.valkey` when it needs a Redis-compatible cache or queue, and the chart Secret when it needs credentials. Never make SQLite or another local-file database the default, don't add template logic to switch databases or credentials, and don't add `ci/` files for non-recommended setups. Users switch setups by overriding values or `env`.
- No real or reusable passwords are committed: dependency passwords default to the visible placeholders `PLACEHOLDERPASSWORD` / `PLACEHOLDERROOTPASSWORD`, the render fails when a password is set empty, and charts or users must override the placeholder. Never use Helm `lookup` or `randAlphaNum` in templates (common and charts), they are strictly prohibited, also as a fallback.
- User data must be stored on persistent volumes.
- Security:
  - Never commit secrets, tokens, private keys or real credentials.
  - Give credentials to containers with `secretKeyRef` to a Secret, never as plain `env` values or in ConfigMaps, and don't print them in notes or logs.
  - Never ship an app's default login (e.g. `admin`/`admin`): initial admin credentials come from the chart Secret via `secretKeyRef` with a visible `PLACEHOLDER...` value, and the docs say the user must change it.
  - Keep the "restricted" Pod Security defaults of `common` (UID/GID 568, read-only root filesystem, no privilege escalation, all capabilities dropped). Relax them only when the app needs it, as little as possible, with a comment explaining why.
  - Report vulnerabilities privately to <info@truecharts.org>, not in public issues or PRs.
- When editing `charts/library/common`:
  - also update the Helm unit tests in `charts/library/common-test/tests`
  - update the JSON schema in `schemas/` for every added, changed or removed key, and fail on removed keys in `templates/values/_deprecations.tpl`
  - set `"additionalProperties": false` on objects with a fixed set of keys; `"additionalProperties": true` is ONLY allowed on the values root
  - arbitrary keys (services, workloads, ingresses, envs, anything with an `objectName` or a spawner) use `"properties": {}` with the typed object schema in `additionalProperties`, see the library schema instructions
  - only put a key in the schema when `common` reads or defines it, never because a stable or incubator chart sets it; fix such a chart in a separate PR to `master` instead
  - never use a placeholder `"additionalProperties": true` to skip listing the keys of a fixed object; type every key, and type the values of name-keyed maps
  - the only intended open pass-through objects are the three Envoy Gateway policy specs of `route.<name>.integrations.envoy` (`securityPolicy`, `backendTrafficPolicy`, `extensionPolicy`); document any such exception in the schema description
  - don't edit the generated `docs/` pages; change the schema or `examples/` and run `generate_docs.py`, and regenerate `complete-values-structure.yaml` and `template-keys-structure.yaml`
  - change the schema in `values.schema.source.json` and `schemas/`, and regenerate `values.schema.json` with `generate_bundled_schema.py`
  - bump `common`'s version, but never `common-test`'s
  - keep it compatible with Helm 3.14+ and Kubernetes 1.33+

## Tooling and validation

- Use the latest Helm 4 release and the latest helm-unittest plugin, never an older version. On Helm 4, install the plugin with `helm plugin install https://github.com/helm-unittest/helm-unittest --verify=false`.
- Run `pre-commit` on your changes before finalizing.
- For app charts:
  - `helm dependency build`, `helm lint --strict` and `helm template` on the chart
  - `result_file=/tmp/lint_result.txt .github/scripts/tc-lint.sh '["charts/<train>/<chart>"]' origin/master`
- For common library changes, run `./run_common_tests.sh`. It installs Helm and helm-unittest when missing (always the latest), runs the unit tests in a scratch copy, then runs the schema checks, including `check_unittest_schema_coverage.py`, which needs a unittest for every schema key, type, enum value, pattern and other rule. `UNITTEST_FILES='tests/<area>/*.yaml' SKIP_SCHEMA_TESTS=1` runs a single area.
- Chart docs cover only app-specific behavior: required overrides (passwords, initial admin), prerequisites (e.g. CloudNativePG for the default `postgresql` `mode: operator`) and caveats. Don't repeat `common` documentation in every chart.
- Use conventional-commit PR titles with the chart name as the scope, e.g. `fix(plex): ...`, and target `master`.
- While a PR is under review, add commits; don't force-push, amend or rebase the branch. Reviewers need to see what changed, and PRs are squash-merged.
- Tell the user that contributions need a signed [Contributor License Agreement](https://cla-assistant.io/trueforge-org/truecharts), which only they can sign. The `license/cla` check on the PR shows the status.
- Fill in the [organization's PR template](https://github.com/trueforge-org/.github/blob/main/.github/PULL_REQUEST_TEMPLATE.md), and add the notice `🤖 This PR is AI generated.` to its Notes section when an AI agent wrote the PR. Use it instead of a "Generated with ..." line.
