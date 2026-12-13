#!/usr/bin/env bash
# Install the English build of the ship skill.
#
#   ./scripts/install.sh              -> ~/.config/opencode/skills/ship  (global)
#   ./scripts/install.sh .opencode    -> ./.opencode/skills/ship         (project)
#
# A previous install is moved aside, never deleted.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/src/en/ship"
TARGET="${1:-$HOME/.config/opencode/skills}"

[[ -f "$SRC/SKILL.md" ]] || { echo "missing $SRC/SKILL.md"; exit 1; }

mkdir -p "$TARGET"

# Backups go into a hidden directory: OpenCode skips hidden paths when discovering skills,
# so a backup never shows up as a second skill.
BACKUP_DIR="$TARGET/.backups"

if [[ -e "$TARGET/ship" ]]; then
  stamp="$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$BACKUP_DIR"
  mv "$TARGET/ship" "$BACKUP_DIR/ship.$stamp"
  echo "backed up old install to $BACKUP_DIR/ship.$stamp"
fi

cp -r "$SRC" "$TARGET/ship"

# Keep the last three backups, drop the rest.
if [[ -d "$BACKUP_DIR" ]]; then
  ls -1dt "$BACKUP_DIR"/ship.* 2>/dev/null | tail -n +4 | xargs -r rm -rf
fi

echo "installed -> $TARGET/ship"
echo
echo "files:"
find "$TARGET/ship" -type f -printf '  %P\n' | sort
echo
echo "next: start a fresh session and say what you want to build."
echo "the agent should read docs/STATE.md first, or start at step 0."
