#!/usr/bin/env bash
# Lint the step-1 system map against the ontology's mechanical rules.
#
#   scripts/check-map.sh docs/1-idea/system-map.md
#
# The map is the table set, not the Mermaid picture. This checks shape and cross-references,
# not meaning: a person still answers the seven competency questions and the stranger test.

set -uo pipefail

# Associative arrays need bash 4; macOS ships bash 3.2. Re-exec with a newer bash if one is
# installed, otherwise say what to do instead of failing on a syntax error.
if (( BASH_VERSINFO[0] < 4 )); then
  for candidate in /opt/homebrew/bin/bash /usr/local/bin/bash; do
    if [[ -x "$candidate" ]]; then
      exec "$candidate" "$0" "$@"
    fi
  done
  echo "check-map.sh needs bash 4 or newer; this is bash $BASH_VERSION." >&2
  echo "Install one (brew install bash) and run: /opt/homebrew/bin/bash $0 <map>" >&2
  exit 2
fi

file="${1:-}"
if [[ -z "$file" || ! -f "$file" ]]; then
  echo "usage: check-map.sh <docs/1-idea/system-map.md>" >&2
  exit 2
fi

# Normalise CRLF: a map saved on Windows must not fail every heading check.
clean="$(mktemp "${TMPDIR:-/tmp}/check-map.XXXXXX")" || exit 2
trap 'rm -f "$clean"' EXIT
tr -d '\r' < "$file" > "$clean"
file="$clean"

bad=0
fail() { echo "FAIL $*" >&2; bad=1; }
note() { echo "note $*"; }

# --- level ----------------------------------------------------------------
level="$(sed -n 's/^Level:[[:space:]]*//p' "$file" | head -1 | tr -d '[:space:]')"
case "$level" in
  M0|M1|M2) ;;
  *) fail "missing 'Level: M0|M1|M2' line"; level="M0" ;;
esac

atleast() { # atleast M1 -> true when the file is M1 or M2
  case "$1" in
    M0) return 0 ;;
    M1) [[ "$level" == "M1" || "$level" == "M2" ]] ;;
    M2) [[ "$level" == "M2" ]] ;;
  esac
}

# --- sections and tables --------------------------------------------------
section() {
  awk -v h="## $1" '
    $0 == h { inside = 1; next }
    inside && /^## / { exit }
    inside { print }
  ' "$file"
}

present() { section "$1" | grep -q '[^[:space:]]'; }

# table <section> <wanted header, tab separated> -> rows, cells joined by TAB.
# A wrong header row is reported once as "!HEADER<TAB>actual".
table() {
  section "$1" | awk -v want="$2" '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    /^[[:space:]]*\|/ {
      n = split($0, a, "|")
      if (n < 3) next
      row = ""
      for (i = 2; i < n; i++) row = row (i > 2 ? "\t" : "") trim(a[i])
      if (!hdr) {
        if (row != want) { print "!HEADER\t" row; exit }
        hdr = 1; next
      }
      m = split(row, c, "\t")
      sep = 1
      for (i = 1; i <= m; i++) if (c[i] !~ /^:?-{3,}:?$/) sep = 0
      if (sep) next
      if (row ~ /^[[:space:]]*$/) next
      print row
    }'
}

ROWS=()
load() { # load <section> <header>; false when the header is wrong
  local out
  out="$(table "$1" "$2")"
  ROWS=()
  if [[ "$out" == "!HEADER"* ]]; then
    fail "section '## $1' has the wrong header row; wanted: $(printf '%s' "$2" | tr '\t' '|')"
    return 1
  fi
  [[ -z "$out" ]] && return 0
  mapfile -t ROWS <<< "$out"
  return 0
}

declare -A SEEN=() ACTOR=() RECORD=() ANYID=() LABEL=() KIND=()
declare -A ACT_REFS=() REC_REFS=() CONSTRAINT=()

id_ok() { # id_ok <prefix> <id> <section>
  [[ "$2" =~ ^${1}-[A-Za-z0-9][A-Za-z0-9-]*$ ]] || {
    fail "$3: id '$2' must look like ${1}-<name>"; return 1; }
  [[ -z "${SEEN[$2]:-}" ]] || { fail "$3: duplicate id '$2'"; return 1; }
  SEEN["$2"]=1
  return 0
}

# --- actors ---------------------------------------------------------------
present "Actors" || fail "missing section '## Actors'"
load "Actors" $'id\tlabel\trole_of\tartifact' || true
for r in ${ROWS[@]+"${ROWS[@]}"}; do
  IFS=$'\t' read -r id label role art <<< "$r"
  id_ok A "$id" "Actors" || continue
  ACTOR["$id"]=1; ANYID["$id"]=1; LABEL["$id"]="$label"; KIND["$id"]="actor"
  [[ -n "$label" ]] || fail "Actors/$id: empty label"
  [[ "$role" =~ ^(person|team|system)$ ]] || fail "Actors/$id: role_of must be person, team or system (got '$role')"
  if atleast M1; then
    [[ -n "$art" && "$art" != "-" ]] || fail "Actors/$id: empty artifact"
  fi
done

# --- records --------------------------------------------------------------
present "Records" || fail "missing section '## Records'"
load "Records" $'id\tlabel\tfields\tstates\tartifact' || true
for r in ${ROWS[@]+"${ROWS[@]}"}; do
  IFS=$'\t' read -r id label fields states art <<< "$r"
  id_ok R "$id" "Records" || continue
  RECORD["$id"]=1; ANYID["$id"]=1; LABEL["$id"]="$label"; KIND["$id"]="record"
  [[ -n "$label" ]] || fail "Records/$id: empty label"
  if [[ -z "$fields" || "$fields" == "-" ]]; then
    fail "Records/$id: needs at least one field as name:personal or name:not-personal"
  else
    IFS=',' read -r -a fs <<< "$fields"
    for f in "${fs[@]}"; do
      f="$(printf '%s' "$f" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
      [[ "$f" =~ ^[A-Za-z0-9_.-]+:(personal|not-personal)$ ]] || \
        fail "Records/$id: field '$f' must be name:personal or name:not-personal"
    done
  fi
  if atleast M1; then
    [[ -n "$art" && "$art" != "-" ]] || fail "Records/$id: empty artifact"
  fi
done

# --- actions --------------------------------------------------------------
present "Actions" || fail "missing section '## Actions'"
load "Actions" $'id\tlabel\tactor\tobject\tbefore\tafter\tartifact' || true
for r in ${ROWS[@]+"${ROWS[@]}"}; do
  IFS=$'\t' read -r id label actor object before after art <<< "$r"
  id_ok X "$id" "Actions" || continue
  ANYID["$id"]=1; LABEL["$id"]="$label"; KIND["$id"]="action"
  [[ -n "$label" ]] || fail "Actions/$id: empty label"
  [[ -n "${ACTOR[$actor]:-}" ]] || fail "Actions/$id: actor '$actor' is not an actor id"
  [[ -n "${RECORD[$object]:-}" ]] || fail "Actions/$id: object '$object' is not a record id"
  [[ -n "${before// /}" && "$before" != "-" ]] || fail "Actions/$id: needs a 'before' state"
  [[ -n "${after// /}" && "$after" != "-" ]] || fail "Actions/$id: needs an 'after' state"
  ACT_REFS["$actor"]=1; REC_REFS["$object"]=1
  if atleast M1; then
    [[ -n "$art" && "$art" != "-" ]] || fail "Actions/$id: empty artifact"
  fi
done

# --- constraints ----------------------------------------------------------
if atleast M1; then
  present "Constraints" || fail "missing section '## Constraints'"
  load "Constraints" $'id\tkind\tstatement\tapplies_to\tartifact' || true
  for r in ${ROWS[@]+"${ROWS[@]}"}; do
    IFS=$'\t' read -r id kind stmt to art <<< "$r"
    id_ok C "$id" "Constraints" || continue
    ANYID["$id"]=1; KIND["$id"]="constraint"
    [[ "$kind" =~ ^(never|requires|transition)$ ]] || \
      fail "Constraints/$id: kind must be never, requires or transition (got '$kind')"
    [[ -n "$stmt" ]] || fail "Constraints/$id: empty statement"
    CONSTRAINT["$id"]="$to"
    [[ -n "$art" && "$art" != "-" ]] || fail "Constraints/$id: empty artifact"
  done
fi

# --- out of scope ---------------------------------------------------------
if atleast M1; then
  present "Out of scope" || fail "missing section '## Out of scope'"
  load "Out of scope" $'item\twhy' || true
  (( ${#ROWS[@]} > 0 )) || fail "Out of scope: needs at least one line"
  for r in ${ROWS[@]+"${ROWS[@]}"}; do
    IFS=$'\t' read -r item why <<< "$r"
    [[ -n "$item" && -n "$why" ]] || fail "Out of scope: a line is missing its item or reason"
  done
fi

# --- services -------------------------------------------------------------
declare -A SERVICE=()
if atleast M2; then
  present "Services" || fail "missing section '## Services'"
  load "Services" $'id\tlabel\tlayer\tcost\tperiod\tsource\tchecked_on\tfailure\tartifact' || true
  (( ${#ROWS[@]} > 0 )) || fail "Services: level M2 needs at least one service"
  for r in ${ROWS[@]+"${ROWS[@]}"}; do
    IFS=$'\t' read -r id label layer cost period source checked_on failure art <<< "$r"
    id_ok S "$id" "Services" || continue
    ANYID["$id"]=1; SERVICE["$id"]=1; LABEL["$id"]="$label"; KIND["$id"]="service"
    [[ -n "$label" ]] || fail "Services/$id: empty label"
    [[ "$layer" =~ ^(runtime|data|delivery|infra)$ ]] || \
      fail "Services/$id: layer must be runtime, data, delivery or infra (got '$layer')"
    [[ "$cost" =~ ^[0-9]+([.][0-9]+)?$ ]] || fail "Services/$id: cost must be a number, not '$cost'"
    [[ "$period" =~ ^(month|year|once)$ ]] || fail "Services/$id: period must be month, year or once (got '$period')"
    [[ "$source" =~ ^https?:// ]] || fail "Services/$id: source must be an http(s) URL"
    [[ "$checked_on" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || fail "Services/$id: checked_on must be YYYY-MM-DD"
    [[ -n "$failure" && "$failure" != "-" ]] || fail "Services/$id: what happens when it is down?"
    [[ -n "$art" && "$art" != "-" ]] || fail "Services/$id: empty artifact"
  done
elif present "Services"; then
  fail "Services belong to M2 (step 6); this map is $level"
fi

# --- constraints resolve now ---------------------------------------------
# Ontology: Constraint -> Action or Record, never to another constraint or an actor/service.
for id in "${!CONSTRAINT[@]}"; do
  to="${CONSTRAINT[$id]}"
  if [[ ! "$to" =~ ^[XR]- ]]; then
    fail "Constraints/$id: applies_to '$to' must be an Action (X-*) or a Record (R-*)"
  elif [[ -z "${ANYID[$to]:-}" ]]; then
    fail "Constraints/$id: applies_to '$to' is not a node id"
  fi
done

# --- competency questions -------------------------------------------------
present "Competency questions" || fail "missing section '## Competency questions'"
load "Competency questions" $'#\tquestion\tanswer' || true
(( ${#ROWS[@]} == 7 )) || fail "Competency questions: exactly 7 rows expected, found ${#ROWS[@]}"
n=0
for r in ${ROWS[@]+"${ROWS[@]}"}; do
  IFS=$'\t' read -r num q a <<< "$r"
  n=$((n + 1))
  [[ "$num" == "$n" ]] || fail "Competency questions: row $n has number '$num'"
  [[ -n "$a" ]] || fail "Competency questions: row $n has no answer"
  # An id reference must start at a word boundary: "see SaaS-portal" is prose, not S-portal.
  for tok in $(printf '%s' "$a" | grep -oE '(^|[^A-Za-z0-9_-])([AXRCS]-[A-Za-z0-9-]+)' \
      | sed -E 's/^[^A-Za-z0-9_-]//' || true); do
    [[ -n "${ANYID[$tok]:-}" ]] || fail "Competency questions: row $n points at unknown id '$tok'"
  done
done

# --- ML pack (optional) ---------------------------------------------------
if present "ML pack"; then
  load "ML pack" $'key\tvalue\tsource\tchecked_on' || true
  declare -A ML=()
  for r in ${ROWS[@]+"${ROWS[@]}"}; do
    IFS=$'\t' read -r k v src chk <<< "$r"
    [[ -n "$k" ]] && ML["$k"]=1
    [[ -n "$v" ]] || fail "ML pack/$k: empty value"
    [[ -n "$chk" && "$chk" != "-" ]] || fail "ML pack/$k: no date"
    if [[ "$k" == "metric" || "$k" == "drift" ]]; then
      [[ "$src" =~ ^https?:// ]] || fail "ML pack/$k: source must be a URL"
    fi
  done
  for k in dataset labels metric review drift; do
    [[ -n "${ML[$k]:-}" ]] || fail "ML pack: missing row '$k'"
  done
fi

# --- reachability ---------------------------------------------------------
for id in "${!ACTOR[@]}"; do
  [[ -n "${ACT_REFS[$id]:-}" ]] || fail "Actors/$id: no action uses this actor (orphan)"
done
for id in "${!RECORD[@]}"; do
  [[ -n "${REC_REFS[$id]:-}" ]] || fail "Records/$id: no action uses this record (orphan)"
done

# --- size ----------------------------------------------------------------
nactions=0
for id in "${!ANYID[@]}"; do [[ "$id" == X-* ]] && nactions=$((nactions + 1)); done
domain=$(( ${#ACTOR[@]} + ${#RECORD[@]} + nactions ))
case "$level" in
  M0)   (( domain <= 5 ))  || fail "M0: $domain domain nodes, cap is 5 — cut to the rows the questions need" ;;
  M1)   (( domain <= 9 ))  || fail "M1: $domain domain nodes, cap is 9 — move the rest to backlog.md" ;;
  M2)   (( domain <= 12 )) || fail "M2: $domain domain nodes, cap is 12 — move the rest to backlog.md" ;;
esac

# --- technology in the product layer --------------------------------------
# Applies at every level, M2 included: services are the only place technology may be named,
# and they are skipped here because they live in the Services table.
tech='app|api|database|db|server|host|hosting|cloud|http|https|sql|json|docker|kubernetes|redis|postgres|postgresql|mysql|sqlite|mongodb|aws|azure|gcp|vercel|netlify|supabase|firebase|react|reactjs|nextjs|node|python|django|flask|fastapi|rails|express|prisma|drizzle|tailwind|stripe|github|typescript|graphql|webhook'
for id in "${!LABEL[@]}"; do
  [[ "${KIND[$id]}" == "service" ]] && continue
  grep -qiE "(^|[^a-z])($tech)([^a-z]|$)" <<< "${LABEL[$id]}" && \
    fail "${KIND[$id]}s/$id: '${LABEL[$id]}' is technology, not a product word"
done

# --- picture is a view, not a requirement --------------------------------
grep -q '^```mermaid' "$file" || note "no mermaid picture; the tables are still the map"

# --- summary --------------------------------------------------------------
if (( bad )); then
  echo "RESULT: map failed" >&2
  exit 1
fi
echo "RESULT: map ok ($level, $domain domain nodes, $nactions actions, ${#SERVICE[@]} services)"
