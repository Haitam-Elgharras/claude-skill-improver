# Eval prompts

One CSV per skill, named `<skill>.prompts.csv`, where `<skill>` matches a folder
name under `~/.claude/skills/`. `$skill-improver` reads the matching CSV in
Phase 3 and skips the phase for any skill that has no file here.

## Columns

Exactly these six, in this order:

| column | meaning |
|--------|---------|
| `id` | short stable identifier, e.g. `cm-01`. Used in the eval report table. |
| `prompt` | the user message to evaluate against. Quote it if it contains commas. |
| `asset` | path to an image, **relative to this directory** (e.g. `assets/commit-message/diff.png`). Empty string if the prompt needs no image. |
| `should_trigger` | `true` or `false` — whether this prompt should wake the skill at all. |
| `must_contain` | comma-separated substrings that must appear in the output. Empty string to skip the check. |
| `must_not_contain` | comma-separated substrings that must **not** appear. Empty string to skip the check. |

Because `must_contain` and `must_not_contain` are themselves comma-separated,
they almost always need surrounding double quotes in the CSV.

## Evals are reasoned, not executed

There is no runner script in this repo, and that is deliberate — don't go looking
for one. In Phase 3, `$skill-improver` reads the CSV and reasons each row against
the current `SKILL.md`: would this prompt trigger the skill given its name and
description, and would the resulting output satisfy the constraints? It reports
PASS / FAIL per row *before* proposing a patch, so you can see whether the
failure you logged is reproducible from the instructions alone.

The upside is that a row costs one line of CSV and zero infrastructure. The
downside is that it is a judgment call, not a hard assertion — treat the eval
table as evidence, not as a test suite.

## Writing good rows

- **Always include at least one `should_trigger=false` row.** A skill that fires
  when it shouldn't is a severity-5 problem, and it's the failure mode a CSV of
  happy-path rows will never catch.
- **Encode the failure you actually hit.** After logging feedback with
  `$skill-feedback`, add a row whose `must_contain` / `must_not_contain` captures
  it. That row is the regression guard for the patch that follows.
- **Prefer `must_not_contain` for stylistic regressions** — filler phrasing,
  invented sections, hedging — since those are easier to name by their presence
  than by their absence.
- **Keep substrings distinctive.** Both checks are plain substring matches with
  no notion of position, so they can't express "must not *end* with a period" —
  a bare `.` would match any output containing a sentence. Reach for something
  unambiguous instead (`Added` to catch past tense, `feat(` rather than `feat`).

## Images

Drop images under `assets/<skill>/` and reference them from the `asset` column.
`$skill-improver` loads the image and reasons about it alongside the prompt. If
the path doesn't resolve, the row is reported as SKIP rather than FAIL.
