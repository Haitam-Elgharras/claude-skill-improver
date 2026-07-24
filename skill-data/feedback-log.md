# Skill Feedback Log

Append-only. Written by `$skill-feedback`. Read by `$skill-improver`.
Do not edit manually.

## Entry schema

Only blocks **below the marker line** near the bottom of this file are entries. Everything above
it — including the schema below — is documentation.

Each entry uses this exact block format:

```
---entry---
skill: <must match a folder name inside ~/.claude/skills/>
date: <YYYY-MM-DD>
severity: <integer 1–5>
section: <which part of the output was wrong>
issue: <one or two sentences describing what was wrong>
context: <the original prompt that triggered the issue, or "none">
status: open
---entry---
```

Severity scale:
- 1 = minor (slightly unclear wording)
- 2 = noticeable (user had to fix something before using the output)
- 3 = significant (output required substantial rework)
- 4 = major (output was wrong and could not be used)
- 5 = critical (skill triggered when it should not have, or failed to trigger)

`status` is `open` when logged. `$skill-improver` flips it to `resolved` once a
patch addressing that (skill, section) pair has been applied.

## Example entry

This one is commented out so it never gets parsed. It shows what a real entry
looks like once `$skill-feedback` has written it:

<!--
---entry---
skill: commit-message
date: 2026-01-15
severity: 3
section: subject line
issue: Subject line exceeded 72 characters and ended with a period, so it had to
  be rewritten by hand before committing.
context: write a commit message for the staged auth refactor
status: open
---entry---
-->

## Entries

<!-- $skill-feedback appends below this line -->
