#!/usr/bin/env bash
# Lint a step-3 Mermaid ERD against the mechanical rules in stages/3-erd.md.
#
#   scripts/check-erd.sh docs/3-erd/erd.md
#   scripts/check-erd.sh --require-approval docs/3-erd/erd.md   # step 4 gate
#
# Checks shape, not meaning. A person still has to answer the six review questions.
# --require-approval adds the step-3 hard gate: the file must carry an approval line.

set -uo pipefail

require_approval=0
file=""
for arg in "$@"; do
  case "$arg" in
    --require-approval|--approval) require_approval=1 ;;
    -*) echo "unknown option: $arg" >&2; exit 2 ;;
    *)
      if [[ -n "$file" ]]; then echo "only one file argument is accepted" >&2; exit 2; fi
      file="$arg" ;;
  esac
done

if [[ -z "$file" || ! -f "$file" ]]; then
  echo "usage: check-erd.sh [--require-approval] <docs/3-erd/erd.md>" >&2
  exit 2
fi

# Normalise CRLF: a Markdown table saved on Windows must not fail every heading check.
clean="$(mktemp "${TMPDIR:-/tmp}/check-erd.XXXXXX")" || exit 2
trap 'rm -f "$clean"' EXIT
tr -d '\r' < "$file" > "$clean"
file="$clean"

# Collect every mermaid block that holds an erDiagram. A large model splits one block per
# domain; the second block is graded like the first.
block="$(awk '
  /^```mermaid[[:space:]]*$/ { inb=1; buf=""; next }
  /^```[[:space:]]*$/ && inb {
    inb=0
    if (buf ~ /(^|\n)erDiagram[[:space:]]*\n/) { printf "%s\n", buf }
    next
  }
  inb { buf = buf $0 "\n" }
' "$file")"

if [[ -z "$block" ]]; then
  echo "FAIL no mermaid erDiagram block found" >&2
  exit 1
fi

status=0

# --- structural headings and behavior coverage -----------------------------
grep -qE '^(Covers|Bao phủ):.*B[0-9]+' "$file" || { echo "FAIL missing 'Covers: B1, ...' line"; status=1; }
grep -qE '^## (One row is|Một dòng là)' "$file" || { echo "FAIL missing '## One row is' section"; status=1; }
grep -qE '^## (Decisions|Quyết định)' "$file" || { echo "FAIL missing '## Decisions' section"; status=1; }

# --- step-3 hard gate -------------------------------------------------------
if (( require_approval )); then
  grep -qE '^(ERD approved|Duyệt ERD):[[:space:]]*[^[:space:]]' "$file" \
    || { echo "FAIL missing 'ERD approved: <name>, <date>' line; the step-3 gate is not closed"; status=1; }
fi

# --- diagram rules ----------------------------------------------------------
diagram_report="$(printf '%s\n' "$block" | awk '
function fail(msg) { print "FAIL " msg; bad=1 }
function warn(msg) { print "WARN " msg }

{
  line=$0
  sub(/^[[:space:]]+/, "", line); sub(/[[:space:]]+$/, "", line)
  if (line == "") next

  if (line == "erDiagram") { seen=1; next }
  if (!seen) { fail("the first line inside the block must be erDiagram"); next }

  # entity declaration: name {
  if (line ~ /^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\{$/) {
    name=line; sub(/[[:space:]]*\{$/, "", name)
    if (name in declared) fail("entity declared twice: " name)
    declared[name]=1
    order[++nent]=name
    cur=name; inent=1
    haspk[name]=0; hascreated[name]=0
    next
  }
  if (line == "}") { inent=0; cur=""; next }
  if (inent) {
    if (line ~ /(^|[[:space:]])PK([[:space:],]|$)/) haspk[cur]=1
    if (line ~ /(^|[[:space:]])created_at([[:space:]]|$)/) hascreated[cur]=1
    n=split(line, t, /[[:space:]]+/)
    if (n >= 2 && line ~ /(^|[[:space:]])FK([[:space:],]|$)/ && t[2] !~ /_id$/) fail("foreign key does not end in _id: " cur "." t[2])
    next
  }

  # relationship: A card B : label
  if (line ~ /^[A-Za-z_][A-Za-z0-9_]*[[:space:]]+[|}o{.-]+[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*:/) {
    nrel++
    a=line; sub(/[[:space:]].*$/, "", a)

    rest=line; sub(/^[A-Za-z_][A-Za-z0-9_]*[[:space:]]+/, "", rest)
    card=rest; sub(/[[:space:]].*$/, "", card)

    rest2=rest; sub(/^[^[:space:]]+[[:space:]]+/, "", rest2)
    b=rest2; sub(/[[:space:]]*:.*$/, "", b)

    label=rest2; sub(/^[^:]*:/, "", label)
    sub(/^[[:space:]]+/, "", label); sub(/[[:space:]]+$/, "", label)

    if (label == "") fail("relationship " a " -> " b " has no verb label")
    if (card !~ /^(\|\||\|o|o\||\}o|\}\|)(--|\.\.)(\|\||o\||o\{|\|\{)$/)
      fail("relationship " a " -> " b " has invalid cardinality: " card)
    if (card ~ /^(\}o|\}\|)/ && card ~ /(o\{|\|\{)$/)
      fail("many-to-many left as a line: " a " -> " b " (use a junction table)")

    inrel[a]=1; inrel[b]=1
    next
  }

  warn("unrecognised line inside the diagram: " line)
}

END {
  for (e in inrel) if (!(e in declared)) fail("entity used in a relationship but has no attribute block: " e)
  for (i=1; i<=nent; i++) {
    e=order[i]
    if (!(e in inrel)) warn("entity has no relationship: " e)
    if (!haspk[e]) fail("entity has no PK attribute: " e)
    if (!hascreated[e]) warn("entity has no created_at: " e)
  }
  printf "tables=%d relationships=%d\n", nent, nrel
  exit bad ? 1 : 0
}')" || status=1
printf '%s\n' "$diagram_report"

# --- one-row dictionary, per entity ----------------------------------------
entities="$(printf '%s\n' "$block" | awk '
  /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\{[[:space:]]*$/ {
    line=$0; sub(/^[[:space:]]+/, "", line); sub(/[[:space:]]*\{[[:space:]]*$/, "", line)
    print line
  }')"

dictionary="$(awk '
  /^## (One row is|Một dòng là)/ { inside=1; next }
  inside && /^## / { exit }
  inside { print }
' "$file")"

while IFS= read -r e; do
  [[ -n "$e" ]] || continue
  row="$(printf '%s\n' "$dictionary" | grep -E "^\| *\`$e\` *\|" | head -n 1)"
  if [[ -z "$row" ]]; then
    echo "FAIL no 'One row is' dictionary row for: $e"
    status=1
    continue
  fi
  serves="$(printf '%s\n' "$row" | awk -F'|' '{print $4}')"
  onerow="$(printf '%s\n' "$row" | awk -F'|' '{print $3}')"
  ondelete="$(printf '%s\n' "$row" | awk -F'|' '{print $6}')"
  [[ "$serves" =~ B[0-9]+ ]] || { echo "FAIL dictionary row for $e cites no behavior id (B1...)"; status=1; }
  [[ -n "${onerow// /}" ]] || { echo "FAIL dictionary row for $e has no 'one row is' sentence"; status=1; }
  [[ -n "${ondelete// /}" ]] || { echo "FAIL dictionary row for $e has no delete rule"; status=1; }
done <<< "$entities"

# --- the dictionary points back at the diagram ------------------------------
# A row for a table that was renamed or deleted is drift; catch it in the other direction too.
rows="$(printf '%s\n' "$dictionary" | grep -oE '^\| *`[A-Za-z_][A-Za-z0-9_]*` *\|' \
  | sed -E 's/^\| *`([^`]*)`.*/\1/' | sort -u)"
while IFS= read -r t; do
  [[ -n "$t" ]] || continue
  printf '%s\n' "$entities" | grep -qxF "$t" \
    || { echo "FAIL dictionary row '$t' has no matching table in the erDiagram"; status=1; }
done <<< "$rows"

echo
if (( status == 0 )); then
  echo "OK: ERD shape looks valid. Meaning still needs the six review questions."
else
  echo "RESULT: fix the findings above."
fi
exit "$status"
