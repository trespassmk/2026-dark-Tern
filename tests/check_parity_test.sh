#!/usr/bin/env bash
# scripts/check-parity.sh must not go green when it cannot see the theme's
# variables. Runs against scratch copies; the repo files are never modified.
# Usage: tests/check_parity_test.sh
root="$(cd "$(dirname "$0")/.." && pwd)"
script="$root/scripts/check-parity.sh"
theme="$root/theme/2026-dark.css"
plugin="$root/plugin/chrome.css"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
fail=0
expect() { # NAME WANT(0=pass,1=fail) THEME PLUGIN [EXPECTED_COUNT]
  bash "$script" "$3" "$4" > "$tmp/out" 2>&1; rc=$?
  if [ -n "${5:-}" ] && ! grep -q "^$5 theme variables checked" "$tmp/out"; then
    echo "FAIL $1: expected $5 variables checked, got: $(head -n 1 "$tmp/out")"; fail=1; return
  fi
  if { [ "$2" = 0 ] && [ $rc -eq 0 ]; } || { [ "$2" = 1 ] && [ $rc -ne 0 ]; }; then
    echo "ok   $1 (exit $rc)"
  else
    echo "FAIL $1 (exit $rc): $(tail -n 1 "$tmp/out")"; fail=1
  fi
}

expect "repo files agree" 0 "$theme" "$plugin"
# Count of variables the script reads from the real theme; the selector-list
# variant below must read the same number, whatever the palette size is.
want="$(bash "$script" "$theme" "$plugin" 2>&1 | sed -n 's/^\([0-9][0-9]*\) theme variables checked.*/\1/p')"

# A plugin value that differs from the theme is caught.
sed '0,/--accent: #[0-9a-fA-F]*/s//--accent: #ff00ff/' "$plugin" > "$tmp/p-value.css"
expect "changed plugin value" 1 "$theme" "$tmp/p-value.css"

# A variable missing from the plugin is caught.
grep -v -m1 -e '--accent-fill:' "$plugin" > /dev/null && \
  awk '!d && /--accent-fill:/ { d = 1; next } { print }' "$plugin" > "$tmp/p-missing.css"
expect "variable missing from plugin" 1 "$theme" "$tmp/p-missing.css"

# A :root block inside a selector list is still read in full, not skipped.
sed '0,/^:root {/s//:root, html {/' "$theme" > "$tmp/t-list.css"
expect "theme :root inside a selector list" 0 "$tmp/t-list.css" "$plugin" "$want"

# A theme with no readable :root block must fail, not pass with nothing checked.
sed 's/^[ \t]*:root {/html.y {/' "$theme" > "$tmp/t-none.css"
expect "theme with no :root block" 1 "$tmp/t-none.css" "$plugin"

exit $fail
