#!/usr/bin/env bash
# Every rule whose selector line names #tabbar or #widgetbar must sit inside
# @media (prefers-contrast: no-preference), so Tern's high-contrast shades win.
# Heuristic: it reads selector lines that end in `{`, so a tab or status rule
# written without those ids (or with `{` on its own line) is not seen. Add the
# new selector to the pattern below when you add such a rule.
# Usage: tests/chrome_contrast_test.sh [plugin/chrome.css]
f="${1:-plugin/chrome.css}"
awk '
  /^@media/ { inmedia = ($0 ~ /prefers-contrast: no-preference/); next }
  /^}/      { inmedia = 0; next }
  /\{[ \t]*$/ && /(#tabbar|#widgetbar)/ {
    if (!inmedia) { bad++; printf "FAIL line %d outside no-preference gate: %s\n", NR, $0 }
    n++
  }
  END {
    if (n == 0) { print "FAIL: no tab/status rules found"; exit 1 }
    printf "%d tab/status rules checked, %d outside the gate\n", n, bad
    exit bad > 0
  }
' "$f"
