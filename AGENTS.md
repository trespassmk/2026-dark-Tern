# Repository Instructions

## Scope

This repository maintains the Tern `2026-dark` look in two forms:

- `plugin/`: the `dark-2026` Tern plugin (palette, tab/status styling, title and status formatters, program icons). Primary deliverable.
- `theme/2026-dark.css`: the CSS-only theme, kept as the standalone install and as the palette source for the plugin.

`docs/` is local only: the top-level `/*` rule in `.gitignore` ignores it and nothing under it is published. Keep research notes, specs and plans there, but never rely on them being in a clone.

Released: `v1.2.0` (tag on `master`; `v1.1.0` was the first plugin release after the CSS-only `v1.0.0`, and `v0.1.0` the first plugin tag). The tab and status-bar selectors were observed on Tern 0.9.56 (live window and headless session) and the tab strip was re-checked on Tern 1.0.2 (live window; see `plugin/README.md`). The installed manual is now Tern 1.0.2 (`2d7f515`); its documentation was re-audited. Real-window appearance and platform glass remain `[UNVERIFIED]`.

## Source of truth

- Upstream palette (pinned): VS Code `extensions/theme-defaults/themes/2026-dark.json` at `microsoft/vscode@3891537b02` — https://github.com/microsoft/vscode/blob/3891537b02/extensions/theme-defaults/themes/2026-dark.json . JSONC (trailing comma); it includes `dark_modern.json`, which includes `dark_plus.json`, which includes `dark_vs.json`. Read the included layers before attributing a value to the 2026 file. Display label **Dark 2026**; file internal name **2026 Dark**.
- Upstream omp theme schema (pinned): https://github.com/can1357/oh-my-pi/blob/v19.7.1/packages/tui/src/theme/schema.ts . Provenance only: Tern consumes the documented subset, not every schema key.
- Tern 1.0.2 installed manual (`tern docs PAGE`, wins where public web docs lag): `styles/variables`, `guides/themes`, `elements/text`, `guides/chrome`, `styles/index`. Public docs: https://docs.stencil.so/tern/ . 1.0.2 facts used here: the default dark look is `titanium` (`theme_dark: "titanium"`; the Classic theme's dark look is named `dark` with id `classic`, and `tern themes list` has no `dark` id); a CSS theme builds on omp's default look unless `@import` names a base, and its sheet loads after every plugin sheet and wins per declaration (every declaration counts as `!important`; only inline `!important` beats it); `--sf-tint-*` is not listed in the 1.0.2 variables page (use hue roles and `--row-cur`).
- Official theme reference: `docs/theme-official.md` (local only, not committed)
- VS Code Dark 2026 reference: `docs/vscode-dark-2026.md` (local only, not committed; palette, syntax, drift, Tern mapping)
- VS Code Modern UI reference: `docs/vscode-modern-ui.md` (local only, not committed; settings, layout, tabs, frosted glass, color IDs)
- Historical palette snapshot: `docs/old.2026-dark-reference.json` (local only, not committed; stale; invalid JSON; trailing comma at line 305. Read with `grep`, never `jq`, never edit)
- Tern CSS theme: `theme/2026-dark.css` (live copy: `%APPDATA%\Tern\themes\2026-dark.css`)
- Plugin: `plugin/` (manifest `plugin.toml`, `chrome.css`, `window.luau`, `lib/titles.luau`)

## Palette invariants (theme and plugin)

The repo redesign updated `theme/2026-dark.css` and `plugin/chrome.css` for Tern 0.9.60; the contract was re-audited against Tern 1.0.2. Real-window appearance and platform glass remain `[UNVERIFIED]`.

- Surfaces: `--bg-1` input `#191a1b`; `--bg-2` sidebar `#191a1b`; `--bg-3` follows `--tv-bg` `#191a1b` (matches VS Code `terminal.background`); `--bg-4`/`--bg-5`/`--bg-6` cards/widgets/solid floats `#202122`. Keep Tern's glass materials native where VS Code has no direct equivalent.
- File editor: `#121314` / `#bbbebf` via a scoped internal fallback (there is no stable global `--ed-bg`); `.ft` selectors are internal.
- Accent and lines: opaque `--accent` `#3994bc`; accent ring `#3994bcb3`; `--accent-fill` `#297aa0`; `--l2` `#2a2b2c`; `--row-cur` `#ffffff22`.
- omp tool names: `--omp-toolTitle` and the scoped `[data-theme='dark'] .sf-tool-title` rule both use `#fa855e`, a color chosen by the user from the VS Code 2026 Dark reference. This is separate from `--accent` `#3994bc`; keep `#fa855e` for tool headings unless the user changes the selected tool-title color. The scoped rule is required because Tern's Reader/Spine tool heads color `.sf-tool-title` with `--t1`.
- Syntax: numbers use `#b5cea8` (VS Code's effective inherited `constant.numeric`); generic constants use `#79c0ff`. Tern's flat `--tk-number`/`--tk-constant` cannot express every scope VS Code resolves by specificity.
- No obsolete `--sf-tint-*`/`--sf-sel`/`--sf-status-bg` fills; use the 1.0.2 semantic hue roles (`--H-tint`, `--H-tint-strong`, `--H-border`, `--H-ring`), `--row-cur` and `--bg-2`, and leave native materials intact where there is no direct equivalent.
- `--omp-*`: use only the Tern-documented subset of omp text keys (`tern docs styles/variables#theme-token-colors`, `elements/text#program-theme-tokens`); do not assume optional omp schema tokens are consumed by Tern's bundled text protocol; never set `...Bg` tokens.
- Sidebar/panel `#191a1b`; sidebar text `#bfbfbf`; editor text `#bbbebf`.
- Prefer official stable Tern variables from `docs/theme-official.md` and the installed 1.0.2 `styles/variables`. Do not invent variables and expect Tern to consume them.
- Treat `--tn-*`, `--ed-*`, `.ft` selectors and `section.tn-pane...` as version-sensitive internal channels.
- The prior v1.1.0 mapping (terminal `#121314`, `--sf-tint-*` fills) is superseded; do not restore it.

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
- A CSS theme builds on omp's default look unless `@import` names a base; its sheet loads after every plugin sheet and wins per declaration (1.0.2 `guides/themes`, `styles/index`), with every declaration counting as `!important`; only inline `!important` beats it. Plugin CSS is gated on `[data-theme='dark']`, so it paints over whichever dark theme is selected. In 1.0.2 the default dark look is `titanium` (`theme_dark: "titanium"`; the Classic theme's `dark` look has id `classic`, so there is no `dark` theme id). Programs' OSC colors and the picker swatch come only from the selected theme's theme-level values (a CSS theme supplies them through bare `:root` rules); a plugin cannot set them, which is an accepted regression for the plugin.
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

### Theme test-fork workflow (live theme changes; required before deploying to the live theme)

Repository redesigns explicitly authorized by the user (such as this from-scratch `2026-dark.css` rebuild) may edit tracked `theme/2026-dark.css` and `plugin/chrome.css` directly. That authorization does not cover deploying to the live `%APPDATA%\Tern\themes\2026-dark.css`: live deployment still begins as a fork of the live theme and lands only after human review of the diff. Record which authorization applies in the change.

For live theme changes, every edit, experiment, or test begins as a copy of the live theme, not an in-place edit:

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

For live deployments, plugin palette edits follow the same review rule: show the diff of `plugin/chrome.css` against the reviewed theme declarations before landing. For authorized repo redesigns, review the diff of `plugin/chrome.css` against `theme/2026-dark.css` and run `scripts/check-parity.sh` before landing.

### Palette parity

Three palette copies exist (live theme, repo theme, plugin) and drift is the main risk. During an authorized repo redesign, the repo theme and plugin are the source of truth until the human approves deploying them live.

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

- Keep `docs/theme-official.md` aligned with the installed Tern 1.0.2 manual (`tern docs styles/variables`, `guides/themes`, `elements/text`, `guides/chrome`, `styles/index`) and `https://docs.stencil.so/tern/`; the installed manual wins when they disagree.
- Cite official source URLs and the pinned upstream links above for documented behavior. Distinguish 0.9.56 observed behavior (tab/status DOM, live window and headless session), 0.9.60 headless checks, and 1.0.2 documentation findings plus the live-window selector re-check; never present documentation as visual verification.
- Distinguish official stable variables from local/internal mappings and repository-specific choices. Migration cautions for 1.0.2: `--tn-*`, `--ed-*`, `.ft` selectors and `section.tn-pane...` are internal; `--sf-tint-*`/`--sf-sel`/`--sf-status-bg` are not listed in the 1.0.2 variables page; `--sf-*` context variables need fallbacks; `--l1`..`--l4` are hairlines, not backgrounds; do not special-case glass.
- `README.md` documents both installs: plugin (`tern plugin install github.com/<owner>/<repo>/plugin`, `tern plugin link plugin` for development) and CSS theme. State the built-in dark look (`titanium` in 1.0.2; the Classic `dark` look has id `classic`, no `dark` id), the CSS-theme/plugin coexistence rule (theme wins per declaration; plugin adds what the theme is silent on), and the OSC-color/picker-swatch regression.
- Correct attributions: the palette derives from VS Code's **Dark 2026** (`2026-dark.json`, internal name `2026 Dark`), which includes Dark Modern as a base layer; do not call the palette "Dark Modern".
- Do not claim a theme or plugin is live or visually verified without checking the active Tern setting and observing the rendered UI. Mark unobserved redesign/real-window results `[UNVERIFIED]`.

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
