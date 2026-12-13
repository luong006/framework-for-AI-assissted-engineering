#!/usr/bin/env bash
# Regression tests for the ERD checker, the stage set and the reference set.
#
#   tests/run.sh
#
# A valid fixture must pass; an invalid one must fail. Shape only, not meaning.
# Every routed stage and shared reference must exist in English. The Vietnamese working
# copy is checked too when src/vi is present; a published EN-only clone has no src/vi.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECK="$ROOT/src/en/ship/scripts/check-erd.sh"
fail=0

run() { # run <file> <expected-exit> <label>
  local file="$1" want="$2" label="$3" out got
  out="$("$CHECK" "$file" 2>&1)"
  got=$?
  if [[ "$got" == "$want" ]]; then
    echo "  ok    $label (exit $got)"
  else
    echo "  FAIL  $label (exit $got, wanted $want)"
    printf '%s\n' "$out" | sed 's/^/        /'
    fail=1
  fi
}

echo "== ERD checker =="
run "$ROOT/tests/erd/valid.md"   0 "valid ERD passes"
run "$ROOT/tests/erd/large.md"   0 "8-table ERD passes (no fixed cap)"
run "$ROOT/tests/erd/invalid.md" 1 "invalid ERD is rejected"

# The step-4 gate reads the approval line, not the shape. A clean ERD without it must fail.
out="$("$CHECK" --require-approval "$ROOT/tests/erd/valid.md" 2>&1)"; got=$?
if [[ "$got" == 1 && "$out" == *"step-3 gate is not closed"* ]]; then
  echo "  ok    --require-approval rejects an unapproved ERD"
else
  echo "  FAIL  --require-approval on an unapproved ERD (exit $got)"
  printf '%s\n' "$out" | sed 's/^/        /'
  fail=1
fi
out="$("$CHECK" --require-approval "$ROOT/tests/erd/approved.md" 2>&1)"; got=$?
if [[ "$got" == 0 ]]; then
  echo "  ok    --require-approval accepts an approved ERD"
else
  echo "  FAIL  --require-approval on an approved ERD (exit $got)"
  printf '%s\n' "$out" | sed 's/^/        /'
  fail=1
fi

out="$("$CHECK" --no-such-flag "$ROOT/tests/erd/valid.md" 2>&1)"; got=$?
if [[ "$got" == 2 ]]; then
  echo "  ok    unknown option exits 2"
else
  echo "  FAIL  unknown option exits $got, wanted 2"
  fail=1
fi

out="$("$CHECK" /nonexistent 2>&1)"; got=$?
if [[ "$got" == 2 ]]; then
  echo "  ok    missing file exits 2"
else
  echo "  FAIL  missing file exits $got, wanted 2"
  fail=1
fi

echo "== map checker =="
MAP="$ROOT/src/en/ship/scripts/check-map.sh"
maprun() { # maprun <file> <expected-exit> <label>
  local out got
  out="$("$MAP" "$ROOT/tests/map/$1" 2>&1)"
  got=$?
  if [[ "$got" == "$2" ]]; then
    echo "  ok    $3 (exit $got)"
  else
    echo "  FAIL  $3 (exit $got, wanted $2)"
    printf '%s\n' "$out" | sed 's/^/        /'
    fail=1
  fi
}

maprun valid-m0.md 0 "M0 map passes"
maprun valid-m2.md 0 "M2 map passes"
maprun invalid-orphan.md 1 "orphan record is rejected"
maprun invalid-tech.md 1 "technology in the product layer is rejected"
maprun invalid-fields.md 1 "unflagged field is rejected"
maprun invalid-cost.md 1 "non-numeric price is rejected"
maprun invalid-cap.md 1 "M0 row cap is enforced"

out="$("$MAP" /nonexistent 2>&1)"; got=$?
if [[ "$got" == 2 ]]; then
  echo "  ok    missing map exits 2"
else
  echo "  FAIL  missing map exits $got, wanted 2"
  fail=1
fi

echo "== stage set =="
have_vi=0
[[ -d "$ROOT/src/vi/ship" ]] && have_vi=1
for stage in 0-access 1-idea 2-behavior 3-erd 4-database 5-safety \
             6-deploy 7-slice 9-ops 10-prelaunch 11-launch; do
  en_ok=0; vi_ok=0
  [[ -f "$ROOT/src/en/ship/stages/$stage.md" ]] && en_ok=1
  [[ -f "$ROOT/src/vi/ship/stages/$stage.md" ]] && vi_ok=1
  if (( en_ok )) && { (( ! have_vi )) || (( vi_ok )); }; then
    if (( have_vi )); then echo "  ok    $stage (en + vi)"; else echo "  ok    $stage (en)"; fi
  else
    echo "  FAIL  $stage is missing on one side"
    fail=1
  fi
done

echo "== stage contract =="
CONTRACT=(
  "## Load when"
  "## Inputs"
  "## Ask before you build"
  "## Procedure"
  "## Output shape"
  "## Exit criteria"
  "## Hand off"
  "## Common failures"
)
for stage in 0-access 1-idea 2-behavior 3-erd 4-database 5-safety \
             6-deploy 7-slice 9-ops 10-prelaunch 11-launch; do
  f="$ROOT/src/en/ship/stages/$stage.md"
  prev=0
  ok=1
  for h in "${CONTRACT[@]}"; do
    n="$(grep -nF -x "$h" "$f" | head -1 | cut -d: -f1)"
    if [[ -z "$n" || "$n" -le "$prev" ]]; then
      echo "  FAIL  $stage: '$h' missing or out of order"
      ok=0
      fail=1
      break
    fi
    prev="$n"
  done
  (( ok )) && echo "  ok    $stage has the eight sections in order"
done

echo "== reference set =="
for ref in pipeline rules memory quality free-tier decisions ontology craft; do
  en_ok=0; vi_ok=0
  [[ -f "$ROOT/src/en/ship/references/$ref.md" ]] && en_ok=1
  [[ -f "$ROOT/src/vi/ship/references/$ref.md" ]] && vi_ok=1
  if (( en_ok )) && { (( ! have_vi )) || (( vi_ok )); }; then
    if (( have_vi )); then echo "  ok    $ref (en + vi)"; else echo "  ok    $ref (en)"; fi
  else
    echo "  FAIL  $ref is missing on one side"
    fail=1
  fi
done

echo
if (( fail )); then
  echo "RESULT: tests failed."
  exit 1
fi
echo "RESULT: all tests passed."
