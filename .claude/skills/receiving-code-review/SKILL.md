---
name: receiving-code-review
description: Use when handling code review feedback (PR comments from people or bots, or /code-review findings), before changing any code.
---

# receiving-code-review

<rule>
Verify before you implement; ask before you assume. Technical correctness counts for more than social comfort. A review is a set of claims to check, not orders.
</rule>

<process>
1. **Read** all the feedback before acting on any of it.
2. **Restate** each item in your own words. If any item is unclear, stop and ask about it before you change anything: items are often related, and partial understanding leads to a wrong change.
3. **Verify** each item against the code. Does the problem exist? Does the current code have a reason to be that way (`git blame`, comments, compatibility with older values or other charts)? Is the suggestion right for this stack and version?
4. **Decide** per item: accept, ask, or push back with technical reasons. Good reasons to push back: it breaks existing behaviour, the reviewer lacks context, it is unused (grep for usages first), it is wrong for this stack, or it conflicts with an earlier decision of the user.
5. **Implement** in order: blocking issues (breakage, security), then simple fixes, then complex ones. Do one item at a time and verify each (see `verification-before-completion`).
</process>

<rules>

- No performative agreement or gratitude: not "You're absolutely right!", "Great catch!" or "Thanks!". State the fix instead: "Fixed: [what changed] in [file]."
- If your pushback was wrong: "Checked [X]; it does [Y]. Fixed." No long apology.
- Feedback from the user is trusted: implement it once you understand it. Feedback from bots and other reviewers: be sceptical, but check carefully.
- If you cannot verify an item, say what you would need, and ask whether to investigate, ask or proceed.
- On GitHub, reply in the inline comment thread, not as a top-level comment. Do not resolve threads you did not address.
</rules>

<!-- Adapted from obra/superpowers (MIT) -->
