# Repository Instructions

## Scope

This repository maintains the Tern `2026-dark` look in two forms:

- `plugin/`: the `dark-2026` Tern plugin (palette, tab/status styling, title and status formatters, program icons). Primary deliverable.
- `theme/2026-dark.css`: the CSS-only theme, kept as the standalone install and as the palette source for the plugin.

`docs/` is local only: the top-level `/*` rule in `.gitignore` ignores it and nothing under it is published. Keep research notes, specs and plans there, but never rely on them being in a clone.

Released: `v1.1.0` (tag on `master`; `v1.0.0` was the CSS theme alone, `v0.1.0` the first plugin tag). The tab and status-bar selectors were inspected on a headless Tern session (see `plugin/README.md`); the palette over built-in `dark` has not been observed in a real window.

## Source of truth

- Official theme reference: `docs/theme-official.md` (local only, not committed)
- VS Code Dark 2026 reference: `docs/vscode-dark-2026.md` (local only, not committed; palette, syntax, drift, Tern mapping)
- VS Code Modern UI reference: `docs/vscode-modern-ui.md` (local only, not committed; settings, layout, tabs, frosted glass, color IDs)
- Historical palette snapshot: `docs/old.2026-dark-reference.json` (local only, not committed; stale; invalid JSON; trailing comma at line 305. Read with `grep`, never `jq`, never edit)
- Tern CSS theme: `theme/2026-dark.css` (live copy: `%APPDATA%\Tern\themes\2026-dark.css`)
- Plugin: `plugin/` (manifest `plugin.toml`, `chrome.css`, `window.luau`, `lib/titles.luau`)
- Plugin SDK docs: https://docs.stencil.so/tern/ and the installed manual (`tern docs PAGE`). The installed 0.9.56 manual wins over the web docs where they disagree (for example `#widgetbar .wg-seg` replaced `#statusline .sl-plugin`).

## Palette invariants (theme and plugin)

- Sidebar/panel: `#191a1b`; main editor: `#121314` where the applicable Tern editor surface supports it.
- Sidebar text: `#bfbfbf`; editor text: `#bbbebf`.
- Prefer official stable Tern variables from `docs/theme-official.md`. Do not invent variables and expect Tern to consume them.
- Treat `--tn-*` and `--ed-*` variables as version-sensitive implementation channels.
- Do not use omp `...Bg` tokens (`customMessageBg`, `toolPendingBg`, `statusLineBg`) as Tern surface overrides; Tern ignores them for fills.

## Plugin rules

Manifest and layout:

- Plugin id `dark-2026`; `schema = 1`; unknown manifest keys are errors; `styles` total at most 256 KiB.
- Tests and scripts live outside `plugin/` (`tests/`, `scripts/`): the whole package is copied on install and watched.
- `.gitignore` is a whitelist (`/*`). New top-level paths need a `!` entry before they can be committed.

Stylesheet (`plugin/chrome.css`):

- Built-in themes set variables inline on the root element, so palette declarations must be `!important` to win.
- `!important` only inside `@media (prefers-contrast: no-preference)`; Tern's high-contrast shades must win under `prefers-contrast: more`.
- Gate every rule with `[data-theme='dark']`: variables on `:root[data-theme='dark']`, derived tokens on `html.tn-themed[data-theme='dark']`, other rules prefixed. Never `light-dark(var(--x), ...)` and never `@media (prefers-color-scheme)`.
- Light appearance (`theme_light`) stays unpainted.
- A CSS theme beats every plugin sheet. Plugin users select the built-in `dark` theme (`theme_dark: "dark"`). Programs' OSC colors and the picker swatch come only from a CSS theme and are an accepted regression for the plugin.
- Selectors marked `[UNVERIFIED]` in the spec stay unverified until inspected in the real window.

Formatters (`plugin/window.luau`, `plugin/lib/titles.luau`):

- Pure functions, under 4 ms, no `cx`.
- Exact strings: tab `"<dir> · <program>"`, `" (<n>)"` suffix when `panes > 1`, `"~"` for empty cwd, `nil` when `tab.name` is set; window `"<space> — <tab>"`, `nil` when `win.tab == nil`; status `{ { text = basename(cwd), tone = "muted" } }`, `nil` for empty cwd.
- `basename` splits on both `/` and `\` (Tern reports Windows cwd with backslashes).
- `tern.chrome.program_icon` raises on an unknown icon name. Wrap each call in `pcall`, log with `tern.log.warn`, and use only documented icon names.

## Workflow

Work on a branch or worktree, never directly on `master`. Linked plugin work is reviewed as a git diff of the branch. `.worktrees/` is ignored by the whitelist; remove a worktree and its branch after merging.

`tern plugin install` copies the package and replaces a link. After testing the published install, `tern plugin unlink dark-2026` (if linked) or `tern plugin remove dark-2026`, then `tern plugin link plugin` to develop again.

Plugin loop (dev):

```bash
tern plugin link plugin      # use the package in place
tern plugin reload           # expect no "failed:"; list line ends "ready"
tern plugin list
tern plugin unlink dark-2026 # when done or when a spike fails
```

Plugin changes that need a real-window check (palette, tabs, status, light/high-contrast) require an observer. Do not claim a visual result you did not see; mark it `[UNVERIFIED]`.

### Settings safety

- Before any edit to `%APPDATA%\Tern\settings.json`, back it up to `settings.json.bak-<YYYYMMDD-HHMMSS>`.
- Do not change the user's active theme selection (`theme_dark`, `theme_light`) unless the task says so. If a spike changes it, restore from the backup and verify with `sha256sum`.

### Theme test-fork workflow (required for every CSS theme change)

Every theme edit, experiment, or test begins as a copy of the live theme, not an in-place edit:

1. Fork the active theme:
   - Source: `%APPDATA%\Tern\themes\2026-dark.css`
   - Fork: `%APPDATA%\Tern\themes\2026-dark-test.css`

   ```bash
   cp "$APPDATA/Tern/themes/2026-dark.css" "$APPDATA/Tern/themes/2026-dark-test.css"
   ```

2. Make every change in `2026-dark-test.css` only. Leave `2026-dark.css` untouched until the human has reviewed the difference.
3. Show the difference for human review:

   ```bash
   git diff --no-index -- "$APPDATA/Tern/themes/2026-dark.css" "$APPDATA/Tern/themes/2026-dark-test.css"
   ```

4. Land only after the human approves that diff:
   - Take a timestamped backup of the live `2026-dark.css`.
   - Apply the reviewed declarations to `2026-dark.css`.
   - Mirror the same declarations into `theme/2026-dark.css`, then re-check repo/live parity.
   - Port palette changes into `plugin/chrome.css`, then run `scripts/check-parity.sh` (see below). Exit 0 is the landing gate.
   - Delete `2026-dark-test.css`, or replace it with a copy of the landed file, so it cannot be mistaken for live state.
5. If `2026-dark.css` and `theme/2026-dark.css` differ when forking, report the drift and reconcile before editing. The live file is the fork source; the repo copy remains the committed record.

Never commit `*-test.css` (ignored by `theme/*-test.css`), never leave `2026-dark.css` half-edited, and do not change the user's active theme selection; previewing the fork is the human's call.

Plugin palette edits follow the same review rule: show the diff of `plugin/chrome.css` against the reviewed theme declarations before landing.

### Palette parity

Three palette copies exist (live theme, repo theme, plugin) and drift is the main risk.

```bash
scripts/check-parity.sh [THEME] [PLUGIN]
# defaults: $APPDATA/Tern/themes/2026-dark.css  plugin/chrome.css
```

Exit 0 when every `--name: value` declared in the theme's `:root` blocks (the bare `:root` block and the one inside `@media (prefers-contrast: no-preference)` in `theme/2026-dark.css`) appears in the plugin's dark block with the same value, ignoring `!important`, whitespace and selector prefix. Element-scoped rules (ask card, `nav.ft`, tool heads) are excluded. Exit 1 lists mismatches.

## Testing

- Luau tests live in `tests/` and run outside Tern: `luau tests/titles_test.luau`. Write the failing test first and watch it fail. The Luau CLI is not installed system-wide; unpack a release into the ignored `.superpowers/tools/luau/`.
- Shell tests: `tests/check_parity_test.sh` (parity script) and `tests/chrome_contrast_test.sh` (tab and status rules stay inside the no-preference block). Both run against the repo files only.
- The in-Tern check is mandatory regardless: `tern plugin reload` reports `ready`, tabs/window title/status segment render with the `status` widget placed (`widgets classic`), and no `exceeded 4 ms` toast appears.
- If the `luau` CLI is unavailable, mark Luau test results `[UNVERIFIED]` and rely on the in-Tern check only.

## Documentation

- Keep `docs/theme-official.md` aligned with the official Tern documentation at `https://docs.stencil.so/tern/`.
- Cite official source URLs for documented behavior.
- Distinguish official stable variables from local/internal mappings and repository-specific choices.
- `README.md` documents both installs: plugin (`tern plugin install github.com/<owner>/<repo>/plugin`, `tern plugin link plugin` for development) and CSS theme. State that plugin users select built-in `dark` and state the OSC-color regression.
- Do not claim a theme or plugin is live or visually verified without checking the active Tern setting and observing the rendered UI.

## Verification

After documentation edits:

```text
- Check Markdown structure and balanced code fences.
- Check required official source links.
- Check that documented variable families remain complete.
```

After CSS theme edits:

```text
- Check CSS syntax and variable names.
- Confirm the active theme selection in Tern settings.
- Allow the theme watcher to reload, then visually inspect the affected surface.
```

After plugin edits:

```text
- tern plugin reload: no "failed:", list line ends "ready", no "plugin style sheet has errors" in the Tern log.
- scripts/check-parity.sh exits 0 after any palette change; tests/check_parity_test.sh exits 0 after any change to the script.
- tests/chrome_contrast_test.sh exits 0 after any tab/status rule change (those rules stay inside the no-preference block).
- luau tests/titles_test.luau passes after any formatter change.
- Visually inspect dark, light appearance (must be unpainted) and high contrast (Tern shades win).
- Disabling the plugin (plugins_disabled) reverts to stock dark with no residue.
```

## Editing boundaries

- Do not modify `docs/old.2026-dark-reference.json` unless explicitly requested.
- Do not modify backups unless explicitly requested.
- Do not commit `*-test.css`, `*.bak-*`, or `.superpowers/`.
- Avoid unrelated formatting changes.
