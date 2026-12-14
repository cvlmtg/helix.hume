#!/usr/bin/env bash
# invariants this repo documents that only this script enforces:
# - README's Requirements version matches plugin.scm's minimum HUME version
# - every top-level define and every command name uses this plugin's prefix
# - no tabs or trailing whitespace in a .scm file.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

PREFIX="helix/"

fail=0
note() {
    echo "lint: $1" >&2
    fail=1
}

# --- README's Requirements vs plugin.scm's minimum HUME version -------------
min_version="$(source tests/lib.sh && echo "$MIN_HUME_VERSION")"
readme_version="$(grep -oE '^- HUME [0-9]+\.[0-9]+\.[0-9]+ or later\.' README.md | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' || true)"
if [[ "$min_version" != "$readme_version" ]]; then
    note "README Requirements says HUME $readme_version, but plugin.scm requires $min_version"
fi

# --- every top-level define uses $PREFIX ------------------------------------
# Matches both (define name ...) and the (define (name args) ...) shorthand.
bad_defines="$(grep -oE '^\(define[[:space:]]+\(?[a-zA-Z0-9!?*/<>=+-]+' plugin.scm \
    | grep -oE '[a-zA-Z0-9!?*/<>=+-]+$' \
    | grep -v "^${PREFIX}" || true)"
for name in $bad_defines; do
    note "plugin.scm: top-level define \"$name\" doesn't start with \"$PREFIX\" (CONTRIBUTING.md's naming convention)"
done

# --- every command name uses $PREFIX -----------------------------------------
bad_commands="$(grep -oE '\(define-command! "[^"]+"' plugin.scm \
    | grep -oE '"[^"]+"' | tr -d '"' \
    | grep -v "^${PREFIX}" || true)"
for name in $bad_commands; do
    note "plugin.scm: command \"$name\" doesn't start with \"$PREFIX\""
done

# --- whitespace hygiene in .scm files ---------------------------------------
tab="$(printf '\t')"
while IFS= read -r -d '' file; do
    if grep -q "$tab" "$file"; then
        note "$file: contains a tab"
    fi
    if grep -qE ' +$' "$file"; then
        note "$file: has trailing whitespace"
    fi
done < <(find . -name '*.scm' -not -path './.git/*' -print0)

if [[ "$fail" -eq 0 ]]; then
    echo "lint: clean"
else
    exit 1
fi
