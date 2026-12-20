#!/usr/bin/env bash
# Scaffold a project that follows the pipeline.
#
#   scripts/new-project.sh ../cafe-booking
#   scripts/new-project.sh ../cafe-booking "Dat ban cho Ca phe Suong Mai"
#   scripts/new-project.sh ../api-service --engineer
#
# Creates the folder tree, AGENTS.md, docs/README.md, skills/, an empty lock file and a
# STATE.md sitting at step 0. Never overwrites an existing file.
# --engineer writes the technical-owner line instead of the non-technical-founder line.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# The repository layout differs between the working copy (src/en/ship) and the published
# clone (ship/ at the root). Use whichever is present.
if [[ -d "$ROOT/ship" ]]; then
  SHIP="$ROOT/ship"
else
  SHIP="$ROOT/src/en/ship"
fi
TPL="$SHIP/templates"

engineer=0
positional=()
for arg in "$@"; do
  case "$arg" in
    --engineer) engineer=1 ;;
    *) positional+=("$arg") ;;
  esac
done

DIR="${positional[0]:?usage: new-project.sh <dir> [\"one sentence about the project\"] [--engineer]}"
NAME="$(basename "$DIR")"
LINE="${positional[1]:-TODO(one sentence: what this is, and for whom)}"
TODAY="$(date +%Y-%m-%d)"

if (( engineer )); then
  OWNER_MODE=$'A software engineer: skip basics, go straight to the technical decision and the\n  evidence; keep every approval gate, hard rule and real-output requirement.'
else
  OWNER_MODE=$'Not a programmer: explain in plain language, decide technical details yourself,\n  ask only what changes the outcome.'
fi

[[ -d "$TPL" ]] || { echo "missing templates at $TPL"; exit 1; }

mkdir -p "$DIR"/docs/{0-intake,1-idea,2-behavior,3-erd,5-safety,6-deploy,7-slices,9-ops,10-prelaunch,11-launch,adr,research}
mkdir -p "$DIR"/db/{migrations,seed}
mkdir -p "$DIR"/{app,skills,scripts}
mkdir -p "$DIR"/app/{src/{web,api,shared},tests/{unit,e2e}}

render() { # render <template> -> stdout
  # Literal replacement: no regex, and `&`, `|`, `\` in a project name or sentence stay as typed.
  # sed and awk gsub() both read `&` in a replacement as "the whole match", which silently
  # corrupted the scaffold when the sentence was "App & web".
  local line
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line//'{{PROJECT}}'/"$NAME"}"
    line="${line//'{{ONE_SENTENCE}}'/"$LINE"}"
    line="${line//'{{OWNER}}'/TODO(name)}"
    line="${line//'{{OWNER_MODE}}'/"$OWNER_MODE"}"
    printf '%s\n' "$line"
  done < "$1"
}

put() { # put <template> <destination>
  local src="$TPL/$1" dst="$DIR/$2"
  if [[ -e "$dst" ]]; then
    echo "skip   $2 (exists)"
    return
  fi
  render "$src" > "$dst"
  echo "create $2"
}

put AGENTS.md            AGENTS.md
put docs-README.md       docs/README.md
put skills-README.md     skills/README.md

if [[ -f "$SHIP/scripts/check-erd.sh" ]]; then
  cp "$SHIP/scripts/check-erd.sh" "$DIR/scripts/check-erd.sh"
  chmod +x "$DIR/scripts/check-erd.sh"
  echo "create scripts/check-erd.sh"
fi

if [[ -f "$SHIP/scripts/check-map.sh" ]]; then
  cp "$SHIP/scripts/check-map.sh" "$DIR/scripts/check-map.sh"
  chmod +x "$DIR/scripts/check-map.sh"
  echo "create scripts/check-map.sh"
fi

if [[ ! -e "$DIR/.gitattributes" ]]; then
  cat > "$DIR/.gitattributes" <<'GITATTR'
# Normalise line endings in every clone, whatever the OS. A CRLF copy of a Markdown table
# breaks the checkers and the diffs.
* text=auto eol=lf
*.sh text eol=lf
GITATTR
  echo "create .gitattributes"
fi

if [[ ! -e "$DIR/.gitignore" ]]; then
  cat > "$DIR/.gitignore" <<'GITIGNORE'
node_modules/
dist/
build/
.next/
.env
.env.*
!.env.example
!.env.local.example
.DS_Store
GITIGNORE
  echo "create .gitignore"
fi

if [[ ! -e "$DIR/.env.example" ]]; then
  cat > "$DIR/.env.example" <<'ENV'
# Copy to .env.local and fill in. Never commit real values.
# DATABASE_URL=
# AUTH_SECRET=
ENV
  echo "create .env.example"
fi

if [[ ! -e "$DIR/app/README.md" ]]; then
  cat > "$DIR/app/README.md" <<'APP'
# App

One deployable application (R33). The boundary is named even when it lives in one app.

```
src/web/      pages, components, styles        front end
src/api/      routes, handlers, server logic   back end
src/shared/   types, validation, constants     both
tests/unit/   rule tests
tests/e2e/    the golden path, against a real build
```

A framework with its own convention wins over these names. What matters is that `web/` never
imports from `api/` directly, `api/` never formats HTML, and `shared/` holds no secrets.

Splitting into `apps/web` + `apps/api` needs an ADR with a measured reason.
APP
  echo "create app/README.md"
fi

if [[ ! -e "$DIR/skills/lock.md" ]]; then
  cat > "$DIR/skills/lock.md" <<'LOCK'
# Vendored skills

| Skill | Source | Pin | License | Added | Why |
|---|---|---|---|---|---|
LOCK
  echo "create skills/lock.md"
fi

if [[ ! -e "$DIR/opencode.json" ]]; then
  cat > "$DIR/opencode.json" <<'JSON'
{
  "$schema": "https://opencode.ai/config.json",
  "skills": ["./skills"]
}
JSON
  echo "create opencode.json"
fi

if [[ ! -e "$DIR/docs/PROGRESS.md" ]]; then
  cat > "$DIR/docs/PROGRESS.md" <<'PROG'
# Progress

Newest entry last. Append only. Six fields per entry: did, decided, changed, verified, next,
blocked. Format and rules: see the `ship` skill, `references/memory.md`.
PROG
  echo "create docs/PROGRESS.md"
fi

if [[ ! -e "$DIR/docs/backlog.md" ]]; then
  cat > "$DIR/docs/backlog.md" <<'BACKLOG'
# Backlog

Ideas parked on purpose. One line each, with why it is not in this version.
Nothing here is a promise; a feature leaves this file only through step 2.
BACKLOG
  echo "create docs/backlog.md"
fi

if [[ ! -e "$DIR/docs/STATE.md" ]]; then
  cat > "$DIR/docs/STATE.md" <<STATE
# State

step: 0
step_status: in_progress
artifacts: []
open_questions: []
blocked_on_human: []
assumptions: []
skills_used:
  - ship
next_action: Ask the two intent questions, then write docs/0-intake/access.md and the step-6 account checklist
last_updated: $TODAY
STATE
  echo "create docs/STATE.md"
fi

echo
echo "scaffolded $DIR"
echo
find "$DIR" -not -path '*/.git/*' | sed "s|^$DIR|.|" | sort
