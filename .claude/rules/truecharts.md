# TrueCharts instructions for Claude Code

These are the TrueCharts-specific parts of the shared `CLAUDE.md`, which is managed in `trueforge-org/.github`.

- The area-specific rules live in `.github/instructions/` and are symlinked into `.claude/rules/`, so Claude Code loads each one only when it works on files matching its `paths:` frontmatter. Update those files, not the shared `CLAUDE.md`.
- New charts start in `charts/incubator/` at `0.1.0`; only a separate PR after an install test moves one to `charts/stable/` at `1.0.0`.
- Keep charts KISS: enable `dependencies.postgresql` when the app supports PostgreSQL, and enable the chart Secret when the chart needs credentials; do not add template logic to switch databases, credentials or Secrets.
- Work on many charts counts as repetitive work, so delegate it to agents as well.
- The `haiku-triage` rule covers `./run_common_tests.sh`, `helm unittest`, `test_schema.py`, the `check_*.py` and `generate_*.py --check` scripts, `tc-lint.sh`, `helm lint`, `pre-commit` and `markdownlint` over many files.
- Never use Helm `lookup` or `randAlphaNum` in templates (common and charts). They are strictly prohibited, also as a fallback. Dependency passwords default to the visible placeholders `PLACEHOLDERPASSWORD` / `PLACEHOLDERROOTPASSWORD`, the render fails when a password is set empty, and charts or users must override the placeholder.
