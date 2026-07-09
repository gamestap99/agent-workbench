#!/usr/bin/env bash
#
# Install this repo's Claude Code skills into ~/.claude/skills/.
#
#   ./install.sh            # symlink each skill (updatable via `git pull`) — default
#   ./install.sh --copy     # copy instead of symlink (portable; no repo needed after)
#   ./install.sh --force     # replace an existing ~/.claude/skills/<name>
#
# Skills are auto-discovered as skills/*/SKILL.md, so new skills are picked up
# automatically. The claude.ai/ bundle is skipped (it's for claude.ai upload, not
# Claude Code). Run again any time; already-correct links are left alone.
#
set -euo pipefail

MODE="link"                                    # link | copy
FORCE=0
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

for arg in "$@"; do
  case "$arg" in
    --copy)  MODE="copy" ;;
    --link)  MODE="link" ;;
    --force) FORCE=1 ;;
    -h|--help)
      sed -n '3,12p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "Unknown arg: $arg (try --help)" >&2; exit 2 ;;
  esac
done

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$DEST"

linked=0 skipped=0
for skill_md in "$REPO"/skills/*/SKILL.md; do
  [ -e "$skill_md" ] || continue
  src="$(cd "$(dirname "$skill_md")" && pwd)"
  name="$(basename "$src")"
  target="$DEST/$name"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$src" ]; then
    echo "ok    $name (already linked)"; continue
  fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    if [ "$FORCE" -ne 1 ]; then
      echo "skip  $name (exists at $target — rerun with --force to replace)"
      skipped=$((skipped + 1)); continue
    fi
    rm -rf "$target"
  fi

  if [ "$MODE" = "link" ]; then
    ln -s "$src" "$target"; echo "link  $name -> $src"
  else
    cp -R "$src" "$target"; echo "copy  $name"
  fi
  linked=$((linked + 1))
done

echo "----"
echo "installed $linked, skipped $skipped, into $DEST"
command -v node >/dev/null 2>&1 || \
  echo "warn  Node.js not found — harness-creator's scripts (.mjs) need it; install Node to use them."
echo "Start a new Claude Code session to pick up the skills."
