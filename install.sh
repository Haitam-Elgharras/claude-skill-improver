#!/usr/bin/env bash
#
# Installs the skill-improver loop into your Claude Code config directory.
#
# Safe to re-run: the two meta-skills are overwritten (they're stateless
# instructions), but your feedback log and eval CSVs are never clobbered.
#
# Usage:
#   ./install.sh                                  # installs into ~/.claude
#   CLAUDE_CONFIG_DIR=/tmp/fake ./install.sh      # installs elsewhere

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

if [ ! -d "$TARGET" ]; then
  echo "error: $TARGET does not exist." >&2
  echo "Run Claude Code once to create it, or set CLAUDE_CONFIG_DIR." >&2
  exit 1
fi

echo "Installing into $TARGET"
echo

# --- meta-skills: always overwrite -------------------------------------------
mkdir -p "$TARGET/skills"
for skill in skill-feedback skill-improver; do
  rm -rf "$TARGET/skills/$skill"
  cp -R "$REPO/skills/$skill" "$TARGET/skills/$skill"
  echo "  installed  skills/$skill"
done

# --- demo skill: only if absent ----------------------------------------------
if [ -d "$TARGET/skills/commit-message" ]; then
  echo "  kept       skills/commit-message (already present)"
else
  cp -R "$REPO/skills/commit-message" "$TARGET/skills/commit-message"
  echo "  installed  skills/commit-message (demo — delete it once you're set up)"
fi

# --- data layer: never clobber -----------------------------------------------
mkdir -p "$TARGET/skill-data/eval-prompts/assets"

if [ -f "$TARGET/skill-data/feedback-log.md" ]; then
  echo "  kept       skill-data/feedback-log.md (already present — not overwritten)"
else
  cp "$REPO/skill-data/feedback-log.md" "$TARGET/skill-data/feedback-log.md"
  echo "  installed  skill-data/feedback-log.md"
fi

for f in "$REPO"/skill-data/eval-prompts/*; do
  name="$(basename "$f")"
  [ -d "$f" ] && continue
  if [ -f "$TARGET/skill-data/eval-prompts/$name" ]; then
    echo "  kept       skill-data/eval-prompts/$name (already present)"
  else
    cp "$f" "$TARGET/skill-data/eval-prompts/$name"
    echo "  installed  skill-data/eval-prompts/$name"
  fi
done

if [ ! -d "$TARGET/skill-data/eval-prompts/assets/commit-message" ]; then
  cp -R "$REPO/skill-data/eval-prompts/assets/commit-message" \
        "$TARGET/skill-data/eval-prompts/assets/commit-message"
  echo "  installed  skill-data/eval-prompts/assets/commit-message/"
fi

# --- verify -------------------------------------------------------------------
echo
missing=0
for path in \
  "skills/skill-feedback/SKILL.md" \
  "skills/skill-improver/SKILL.md" \
  "skill-data/feedback-log.md" \
  "skill-data/eval-prompts/assets"
do
  if [ ! -e "$TARGET/$path" ]; then
    echo "  MISSING    $path" >&2
    missing=1
  fi
done

if ! grep -q '\$skill-feedback appends below this line' \
     "$TARGET/skill-data/feedback-log.md" 2>/dev/null; then
  echo "  WARNING    feedback-log.md is missing the append marker line." >&2
  echo "             \$skill-feedback needs it to know where to write." >&2
  missing=1
fi

if [ "$missing" -ne 0 ]; then
  echo
  echo "Install finished with problems — see above." >&2
  exit 1
fi

if ! git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1; then
  echo "  note: $TARGET is not a git repo, so \$skill-improver cannot commit"
  echo "        its patches (Phase 5). It will still write them to disk."
  echo "        Run 'git init' in $TARGET to get version history for free."
  echo
fi

cat <<'EOF'
Done.

  $skill-feedback    log a problem with a skill's output
  $skill-improver    batch-process the log: eval, patch, commit

Try it: ask the demo skill for a commit message, log feedback on whatever it got
wrong, then run $skill-improver and watch the diff show up for approval.
EOF
