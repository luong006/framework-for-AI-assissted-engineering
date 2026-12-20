#!/usr/bin/env bash
# Install the ship skill.
#
#   ./scripts/install.sh              -> ~/.config/opencode/skills/ship  (global)
#   ./scripts/install.sh .opencode    -> ./.opencode/skills/ship         (project)
#   ./scripts/install.sh <dir>/skills -> <dir>/skills/ship
#
# A previous install is moved aside, never deleted.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# The repository layout differs between the working copy (src/en/ship) and the published
# clone (ship/ at the root). Use whichever is present.
if [[ -d "$ROOT/ship" ]]; then
  SRC="$ROOT/ship"
else
  SRC="$ROOT/src/en/ship"
fi

TARGET="${1:-$HOME/.config/opencode/skills}"
# OpenCode discovers skills only inside a folder named skills/. A project invocation passes
# the config root (.opencode), so add the marker folder unless it is already there.
if [[ "$(basename "$TARGET")" != "skills" ]]; then
  TARGET="$TARGET/skills"
fi

[[ -f "$SRC/SKILL.md" ]] || { echo "missing $SRC/SKILL.md"; exit 1; }

mkdir -p "$TARGET"

# Backups go into a hidden directory: OpenCode skips hidden paths when discovering skills,
# so a backup never shows up as a second skill.
BACKUP_DIR="$TARGET/.backups"

if [[ -e "$TARGET/ship" ]]; then
  stamp="$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$BACKUP_DIR"
  # Two installs inside the same second must not fight over the same directory name.
  dest="$BACKUP_DIR/ship.$stamp"
  n=1
  while [[ -e "$dest" ]]; do
    dest="$BACKUP_DIR/ship.$stamp.$n"
    n=$((n + 1))
  done
  mv "$TARGET/ship" "$dest"
  echo "backed up old install to $dest"
fi

cp -r "$SRC" "$TARGET/ship"

# Keep the last three backups, drop the rest.
# Names carry the timestamp, so a reverse name sort is newest first. One path per line keeps
# spaces in $TARGET from splitting a path, and find/sort are portable (no GNU-only flags).
if [[ -d "$BACKUP_DIR" ]]; then
  n=0
  while IFS= read -r old; do
    n=$((n + 1))
    if (( n > 3 )); then
      rm -rf "$old"
    fi
  done < <(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -name 'ship.*' -print | LC_ALL=C sort -r)
fi

echo "installed -> $TARGET/ship"
echo
echo "files:"
(cd "$TARGET/ship" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | sed 's|^|  |')
echo
echo "next: start a fresh session and say what you want to build."
echo "the agent should read docs/STATE.md first, or start at step 0."
