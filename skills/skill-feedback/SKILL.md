---
name: skill-feedback
description: Log a problem or bad output from any skill so it can be improved later. Use when the user says a skill produced wrong output, missed something, was unclear, or triggered when it should not have. Also triggers on "log feedback", "report a skill issue", "something went wrong with the skill".
---

# Skill Feedback

## Purpose

Collect structured feedback about any domain skill and append one entry to
`~/.claude/skill-data/feedback-log.md`. Do not modify any skill file. Do not
attempt to fix anything. Only log.

## Step 1 — Identify the skill

The user must name the skill. It must match a folder name inside
`~/.claude/skills/`. If it does not match, list the available folders and ask
the user to confirm which one they mean.

Do not accept meta-skills (`skill-feedback`, `skill-improver`) as targets.
If the user names one of those, say: "Meta-skills cannot be logged as feedback
targets. Did you mean one of your domain skills?" and list them.

## Step 2 — Collect required inputs

Ask for any inputs not already present in the user's message.
Ask all missing inputs in a single message, never one at a time.

Required:
- **section** — which part of the output was wrong, described as concisely as
  possible (e.g. "test steps", "acceptance criteria", "trigger", "format").
- **issue** — what exactly was wrong. One or two sentences.
- **severity** — integer 1 to 5 (see scale in feedback-log.md).

Optional:
- **context** — the original prompt that caused the issue.

## Step 3 — Append the entry

Read `~/.claude/skill-data/feedback-log.md` to confirm it exists. If it does
not exist, stop and say: "feedback-log.md not found at
~/.claude/skill-data/feedback-log.md — run install.sh from the
claude-skill-improver repo to create it."

Append a new block at the very bottom of the file, after the line
`<!-- $skill-feedback appends below this line -->`, using this exact format
with no extra whitespace or blank lines between fields:

---entry---
skill: <skill>
date: <today YYYY-MM-DD>
severity: <severity>
section: <section>
issue: <issue>
context: <context or "none">
status: open
---entry---

## Step 4 — Confirm

Reply with exactly:
"Logged. Feedback added for `<skill>` — section: <section>, severity: <severity>/5.
Run `$skill-improver` when you want to batch-process feedback."

## Rules

- Never edit any SKILL.md file.
- Never modify existing entries in feedback-log.md. Only append.
- One entry per invocation. If the user mentions multiple issues, log the
  most severe one and ask them to invoke $skill-feedback again for the others.
