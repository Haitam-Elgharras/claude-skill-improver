# claude-skill-improver

**Feedback-driven self-improvement for Claude Code skills.** Log what a skill got wrong while
you're working, then batch-process that log later: evaluate, patch the `SKILL.md`, commit.

I've been running this on my own skills for a while now and it works pretty well for me — my
skills stopped repeating the same mistakes, and `git log` became a readable history of how each
one got better. I'm sharing it because the pattern seems generally useful, and **I'd genuinely
like feedback on it** — see [Feedback welcome](#feedback-welcome) at the bottom.

---

## The problem

A skill that gets something wrong gets it wrong the same way next week.

You notice it mid-task: the ticket is missing test steps, the commit subject is 94 characters, the
summary invented a section. But stopping to fix the `SKILL.md` right then is a context switch you
don't want, so you fix the output by hand and move on. The lesson evaporates. Three weeks later
you're hand-fixing the same thing, with no record that it ever happened before.

Two skills fix that, and they split along the thing that actually matters — **when** you have
attention for it:

| | when | what it does |
|---|---|---|
| `$skill-feedback` | mid-task, 10 seconds | appends one structured entry to a log. Touches nothing else. |
| `$skill-improver` | when you choose to | reads the log, evaluates, proposes one patch, commits after you approve |

---

## Architecture

![Architecture of the feedback loop](docs/architecture.png)

Editable source: [`docs/architecture.excalidraw`](docs/architecture.excalidraw) — open it at
[excalidraw.com](https://excalidraw.com) if you want to adapt it.

---

## The two gates

This is the part I'd point at first. An agent that can rewrite its own instructions is only
useful if you can predict when it will. So there are exactly two places where things stop:

**Gate 1 — the actionability threshold.** A `(skill, section)` pair is only patched if it has
**2 or more open entries**, or **any single entry at severity 4–5**. One mild complaint is noise;
the same complaint twice is a pattern. Everything below the line stays `open` and is silently
skipped, so the log doubles as a backlog rather than a to-do list that nags.

**Gate 2 — your explicit yes.** The patch is shown as an exact `BEFORE` / `AFTER` diff on one
section of one file, with a one-sentence reason. Nothing is written until you answer `yes`.
`no` leaves the entries open; `edit` lets you hand it your own replacement text and see the diff
again.

Beyond the gates, the constraints that keep runs boring and predictable:

- **One patch per skill per run.** If three sections are actionable, the highest severity one is
  fixed and the rest stay open for next time. Small diffs are reviewable diffs.
- **Only the flagged section is touched** — never a whole-file rewrite.
- **Quality gates are never removed.** A patch can add a rule or an example; it can't delete a
  required section or loosen an output contract to make a complaint go away.
- **The meta-skills exclude themselves.** `$skill-improver` refuses to patch itself or
  `$skill-feedback`, and `$skill-feedback` refuses to log against them. No self-referential loop.
- **Nothing is automated.** No hooks, no cron, no `settings.json` changes. Both halves run only
  when you invoke them.

---

## Install

```bash
git clone https://github.com/Haitam-Elgharras/claude-skill-improver.git
cd claude-skill-improver
./install.sh
```

That copies into `~/.claude/`:

```
skills/skill-feedback/          the logger
skills/skill-improver/          the batch processor
skills/commit-message/          a demo skill to try the loop on
skill-data/feedback-log.md      the log (never overwritten if it already exists)
skill-data/eval-prompts/        one CSV per skill
```

Re-running is safe: the two meta-skills are refreshed, your log and eval CSVs are left alone.
Set `CLAUDE_CONFIG_DIR` to install somewhere else.

**One prerequisite worth knowing:** `~/.claude` should be a git repo. Phase 5 commits each patch
there, which is what turns the whole thing into a history you can read and revert. If it isn't,
patches still land on disk — you just lose the audit trail. `install.sh` warns you.

---

## Try it in five minutes

The repo ships a small `commit-message` skill purely so you can watch the loop work before
pointing it at anything you care about.

1. **Get a bad output.** Stage something and ask for a commit message. Push it toward a mistake if
   it behaves — the point is to have something to log.
2. **Log it.** `$skill-feedback` → skill `commit-message`, section `subject line`, severity `3`.
   One entry lands in `feedback-log.md`.
3. **Log it again**, differently, so the pair crosses gate 1. (Or log the first one at severity 4
   and skip this step.)
4. **Run `$skill-improver`.** You'll get the grouping table, the eval PASS/FAIL rows read from
   `commit-message.prompts.csv`, then a `BEFORE` / `AFTER` diff and a prompt.
5. **Answer `yes`.** The `SKILL.md` is patched, verified by re-read, committed, and the entries
   flip to `status: resolved`.
6. `git -C ~/.claude log --oneline -1` — there's your skill getting better, in history.

Then delete `skills/commit-message/` and use your own.

---

## Adding your own skills

No wiring. Nothing registers, nothing needs configuring.

- **To make a skill improvable**, it just needs to live at `~/.claude/skills/<name>/SKILL.md`.
  The loop matches by folder name.
- **To give it evals** (optional but worth it), add
  `~/.claude/skill-data/eval-prompts/<name>.prompts.csv`. Columns and conventions are documented
  in [`skill-data/eval-prompts/README.md`](skill-data/eval-prompts/README.md). Without a CSV,
  Phase 3 is skipped and you still get the patch flow.

The habit that makes this pay off: when you log feedback, also add an eval row that encodes the
mistake. The next run tells you whether the patch actually fixed it, and every later run tells you
it hasn't regressed.

---

## Design notes, and what this isn't

Being straight about the trade-offs, since they're the interesting part:

- **The evals are reasoned, not executed.** There's no test runner. Phase 3 reads each CSV row and
  reasons it against the current `SKILL.md`: would this prompt trigger the skill, would the output
  satisfy `must_contain`, would `must_not_contain` stay absent. The upside is that a check costs
  one line of CSV and zero infrastructure. The downside is that it's a judgment call — treat the
  PASS/FAIL table as evidence, not proof.
- **`should_trigger: false` rows matter most.** A skill firing when it shouldn't is the worst
  failure mode and the one a CSV full of happy paths will never catch.
- **The log is append-only on purpose.** Entries are never edited or deleted — only their `status`
  flips. You keep the trail of what was wrong, not just what got fixed.
- **It's deliberately slow.** One patch per skill per run, gated twice. If you want ten fixes,
  that's ten runs. That's the intended feel: this is a ratchet, not a refactor bot.
- **Severity is yours to calibrate.** The 1–5 scale is documented at the top of `feedback-log.md`.
  The thresholds only mean something if you're consistent about it.

---

## Feedback welcome

This works well for how I work, which is exactly why outside eyes would help. Issues and PRs are
open, and I'm especially curious about:

- **The gate-1 thresholds.** Is 2 entries / severity 4 the right line, or should it adapt to how
  much feedback a skill has accumulated overall?
- **Executable evals.** Worth building a real runner for the substring checks, or does that lose
  the "one line of CSV" cheapness that makes people actually write them?
- **Scoring instead of pass/fail.** Would a rubric score per row be more useful than a binary,
  or just harder to trust?
- **Patch scope.** One section per run is safe but slow. Is there a class of change where a
  wider patch is clearly fine?

If you're using it, I'd also just like to know what you pointed it at and whether the log actually
accumulated anything useful.

---

## License

MIT — see [LICENSE](LICENSE).
