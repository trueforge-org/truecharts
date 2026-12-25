---
name: test-driven-development
description: Use when implementing a feature or bug fix in code or chart templates, before writing the implementation.
---

# test-driven-development

<rule>
No production code without a failing test first. If you wrote code before the test, set it aside and write the test first. Code that was never seen to fail proves nothing.
</rule>

<process>
1. **Red.** Write one minimal test for one behaviour, with a clear name. For many similar cases, have `haiku-test-scaffold` copy the shape of an existing test.
   - Charts: a helm-unittest suite next to the existing ones (in TrueCharts, the common library tests).
   - Go: a table test in the package's `_test.go`.
2. **Watch it fail.** Run it (a single test may run directly; a suite goes to `haiku-triage`). It must fail on an assertion because the behaviour is missing, not because of a typo or a render error.
3. **Green.** Write the simplest code that passes. No extra features and no refactor yet.
4. **Watch it pass.** Run the full suite with the matching test skill. It may run in the background while you refactor or start the next case. A green run of only your new test is not a green suite.
5. **Refactor** while staying green, without adding behaviour. Repeat for the next case.
</process>

<rules>

- Bug fixes always start with a test that reproduces the bug.
- A test that passes at once tests existing behaviour or the wrong thing: fix the test.
- Name any suite failure in your report, including ones you did not cause.
- Exempt without asking: docs, Renovate and version bumps, metadata (`Chart.yaml` fields, labels), CI and lint config. Anything else that you want to exempt (prototypes, generated code) needs the user's OK.
</rules>

<!-- Adapted from obra/superpowers (MIT) -->
