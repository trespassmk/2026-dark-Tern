#!/usr/bin/env bash
# Palette parity: every `--name: value` declared in the CSS theme's bare `:root`
# blocks must appear in the plugin's dark blocks with the same value.
#
#   scripts/check-parity.sh [THEME] [PLUGIN]
#   defaults: $APPDATA/Tern/themes/2026-dark.css  plugin/chrome.css
#
# Normalized before comparing: comments, `!important`, whitespace, hex case.
# Plugin side reads only `:root[data-theme='dark']` and
# `html.tn-themed[data-theme='dark']` blocks (also when nested in @media).
# Element-scoped rules (ask card, nav.ft, tool heads) are not compared.
# `color-scheme` is a plain property, not a custom one, and is never compared.
# Assumes one declaration per line and one `{` or `}` per line.
# Theme side reads `:root` blocks, also in a selector list (`:root, html`).
# Exit: 0 ok, 1 mismatches, 2 unreadable input or no theme variables found.
set -u

root="$(cd "$(dirname "$0")/.." && pwd)"
theme="${1:-${APPDATA:-}/Tern/themes/2026-dark.css}"
plugin="${2:-$root/plugin/chrome.css}"

for f in "$theme" "$plugin"; do
  [ -r "$f" ] || { echo "cannot read: $f" >&2; exit 2; }
done

# extract SELECTOR_REGEX FILE -> "name<TAB>value" per declaration, last one wins
extract() {
  tr -d '\r' < "$2" | awk -v sel="$1" '
    function strip(s,   out, i) {
      out = ""
      while (length(s) > 0) {
        if (inc) {
          i = index(s, "*/")
          if (!i) return out
          s = substr(s, i + 2); inc = 0
        } else {
          i = index(s, "/*")
          if (!i) return out s
          out = out substr(s, 1, i - 1); s = substr(s, i + 2); inc = 1
        }
      }
      return out
    }
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    {
      line = trim(strip($0))
      if (line == "") next
      if (line ~ /\{$/) {
        sub(/[ \t]*\{$/, "", line)
        stack[++depth] = line
        next
      }
      if (line ~ /^\}/) { if (depth > 0) depth--; next }
      if (depth > 0 && stack[depth] ~ sel && line ~ /^--[A-Za-z0-9_-]+[ \t]*:/) {
        name = line; sub(/[ \t]*:.*/, "", name)
        val = line; sub(/^[^:]*:[ \t]*/, "", val)
        sub(/;[ \t]*$/, "", val)
        gsub(/[ \t]*!important/, "", val)
        gsub(/[ \t]+/, " ", val)
        v[name] = tolower(trim(val))
        if (!(name in seen)) { seen[name] = 1; order[++n] = name }
      }
    }
    END { for (i = 1; i <= n; i++) printf "%s\t%s\n", order[i], v[order[i]] }
  '
}

t="$(extract '(^|,[ ]*):root([ ]*,|$)' "$theme")"
pfile="$(mktemp)"
trap 'rm -f "$pfile"' EXIT
extract '^(:root|html[.]tn-themed)[[]data-theme=.dark.[]]$' "$plugin" > "$pfile"

printf '%s\n' "$t" | awk -F'\t' -v pfile="$pfile" '
  BEGIN {
    while ((getline l < pfile) > 0) {
      split(l, kv, "\t")
      if (kv[1] != "") pv[kv[1]] = kv[2]
    }
  }
  $1 == "" || $1 == "--color-scheme" { next }
  {
    total++
    if (!($1 in pv)) { printf "MISSING  %s (theme: %s)\n", $1, $2; bad++ }
    else if (pv[$1] != $2) { printf "MISMATCH %s theme=%s plugin=%s\n", $1, $2, pv[$1]; bad++ }
  }
  END {
    printf "%d theme variables checked, %d problem(s)\n", total, bad + 0
    if (total == 0) { print "no theme variables found: is there a :root block?" > "/dev/stderr"; exit 2 }
    exit (bad > 0)
  }
'
