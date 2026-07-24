# Assets for the `commit-message` demo

Eval row `cm-04` references `staged-diff.png` in this folder, which is
intentionally **not** committed — a screenshot of someone else's diff wouldn't
mean anything to you.

Two ways to use this:

1. **Leave it missing.** `$skill-improver` reports row `cm-04` as SKIP with
   `asset file not found`. That's the correct behaviour for a broken asset path,
   and seeing it once tells you what a typo in the `asset` column looks like.
2. **Drop your own.** Screenshot a `git diff --staged` output, save it here as
   `staged-diff.png`, and the row starts evaluating for real — the image is
   loaded and reasoned about alongside the prompt.
