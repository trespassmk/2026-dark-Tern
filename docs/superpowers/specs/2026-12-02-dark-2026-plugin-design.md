# 2026 Dark Tern plugin: design

Status: approved by user (2026-12-02), small project. Revised after two independent
reviews (doc fact-check, plan feasibility) on 2026-12-02.

## Intent
Ship 2026 Dark as a Tern plugin (`plugin/`) so the look also covers Tern chrome a
CSS theme can't: tab and window titles, status-line segments, program icons, tab
styling. Goal: match VS Code 2026 Dark as far as Tern exposes hooks.

## Goals
- Plugin carries the full palette as manifest `styles`, plus tab and status styling.
- Window half registers `tab_title`, `window_title`, `status` formatters and
  `program_icon` choices.
- `theme/2026-dark.css` stays as the CSS-only install.

## Non-goals
Seti file icons; remote-host halves; iOS; VS Code areas Tern has no hook for
(activity bar, VS Code title bar).

## Anti-goals
Painting the light appearance; overriding Tern's high-contrast shades; overriding
user-named tabs; formatters exceeding the 4 ms budget; a plugin entry that fails to
load because of one bad icon name.

## Constraints (official docs, verified on Tern 0.9.41)
- **Built-in themes set variables inline on the root element** (`--accent`, `--t1`..
  `--t4`, `--tv-*`, `--ansi*`, `--omp-*`, `--tn-*`), and inline style beats normal
  author rules. Derived tokens (`--page`, `--panel`, `--l1`..`--l4`, `--pop-bg`, ...)
  are set at `html.tn-themed`. So plugin palette declarations **must be
  `!important`**. Sources: https://docs.stencil.so/tern/styles/variables.html,
  https://docs.stencil.so/tern/styles/css.html (cascade order).
  Verified on 0.9.41 (headless probe, isolated config): `:root[data-theme='dark']
  { --accent: #ff00ff !important; }` repaints the accent, the same rule without
  `!important` does not, and the `[data-theme='dark']` gate leaves light untouched.
  Task 1 repeats this in the real window as a sanity check.
- **A CSS theme beats every plugin sheet, per declaration**: it counts each of its
  declarations as `!important` and loads last. The plugin's palette is overridden
  wherever a CSS theme declares the same property; its tab/status rules still apply
  where the theme is silent. Plugin users select the built-in theme **`dark`**
  (`theme_dark: "dark"`; `tern themes` lists it lowercase).
- **Dark-only gate**: `:root[data-theme='dark']` (Tern sets `data-theme` on the root,
  variables.html). Not `light-dark(var(--x), ...)` (reference cycle, fails per
  css.html) and not `@media (prefers-color-scheme)` (docs contradict themselves).
- **High contrast**: Tern's `prefers-contrast: more` overrides are `!important` and
  plugin sheets load later, so palette `!important` lives **only inside**
  `@media (prefers-contrast: no-preference)`, mirroring `theme/2026-dark.css:206-222`.
- **Programs' colors**: the colors programs query (OSC 4, 10, 11, 12) and the picker
  swatch come only from a CSS theme's bare `:root` rules
  (https://docs.stencil.so/tern/guides/themes.html). The plugin repaints Tern's grid
  but not these. Accepted regression (user's call), documented in README.
- Plugin id `dark-2026` (`^[a-z][a-z0-9-]{0,31}$`; `2026-dark` is invalid). Manifest
  schema 1, unknown keys are errors, `styles` total at most 256 KiB.
- `tern.chrome.program_icon(program, icon)` raises on an unknown icon name; that
  fails the window entry.
- Status segments render inside the `status` widget of the widget bar as
  `#widgetbar .wg-seg[data-plugin='dark-2026']` with `[data-tone]` and `.on`
  (installed 0.9.41 manual, `tern docs guides/chrome`; the web page still says
  `#statusline .sl-plugin`, which 0.9.41 removed: it matches nothing). There is no
  `status_bar` command; segments show only while the bar holds the `status` widget
  (`widgets classic` places it). Other documented selectors: `.tn-dk-c` / `.tn-face`
  with `[data-program]`; one tab selector, `[role='tab'][aria-selected='true']`.
- Tab strip, inspected on 0.9.41 (headless `tern serve --control` + `tern ctl dump`,
  dark theme): `nav#tabbar > div.tb-in > div.tb-tabs.kit-tabs >
  button.tt.kit-tab[role='tab']`, the active tab also `.on` with
  `aria-selected='true'`; stock active fill `rgba(212,212,212,.09)`. Neighbours in
  `div.tb-in`: `button.tn-session-tab` (the "Default" session) and
  `button.tn-pl-scope.kit-tab`, which is also `[role='tab']`, so tab rules are scoped
  `#tabbar .tb-tabs > [role='tab']`. The active top edge is an inset `box-shadow`, so
  it follows the tab's rounded corners (a `border-top` would square them). The status
  bar is `footer#widgetbar > div.wg-row`, hidden with no widgets in that session.
  Not observed: inactive and hover tab colors (one tab only), the widget bar's border
  and segments, high contrast. `section.tn-pane.file .ed-text`, `.sf-tool` and the ask
  card stay [UNVERIFIED] on 0.9.41.
- Tern reports cwd with backslashes on Windows (`~/develop\plugins\x`). `basename`
  must split on both separators (`([^/\\]+)[/\\]*$`); the docs' worked example only
  handles `/`.
- `docs/2026-dark-reference.json` is invalid JSON (trailing comma, line 305) and must
  not be edited (AGENTS.md); read keys with `grep`, not `jq`.
- `.gitignore` is a whitelist (`/*`); new paths need `!` entries to be committable.
- Luau tests run outside Tern with the Luau CLI unpacked to `.superpowers/tools/luau/`
  (ignored by the `/*` whitelist; nothing is installed system-wide).
- AGENTS.md: official variables first; no omp `...Bg` tokens as surface overrides;
  fork-and-review workflow for theme edits; never commit `*-test.css`.

## Approaches considered
- **A. Theme file + chrome-only plugin.** Palette stays in the theme; no `!important`
  fight; programs' colors kept. Two installs.
- **B. Plugin only.** One install; needs `!important` palette; loses OSC colors.
- **C. Plugin writes the theme file.** Writes outside its data folder; rejected.
- **Picked: B** (user's call), regression documented. A is the documented fallback if
  the spike shows inline theme styles cannot be overridden.

## Decisions
- Layout: `plugin/plugin.toml`, `plugin/chrome.css`, `plugin/window.luau`,
  `plugin/lib/titles.luau`. Tests and scripts live outside `plugin/` (the whole
  package is copied on install and watched).
- `chrome.css`: theme palette wrapped in `:root[data-theme='dark']` (and
  `html.tn-themed[data-theme='dark']` for derived tokens), `!important` only inside
  the `prefers-contrast: no-preference` block; non-variable rules
  (`nav.ft`, `.ed-text`, `.sf-tool`, ask card) prefixed with `[data-theme='dark']`.
- Titles (exact strings): tab `"<dir> · <program>"`, `"<dir> (<n>)"` suffix when
  `panes > 1`, `"~"` when `cwd == ""`, `nil` when `tab.name`; window
  `"<space> — <tab>"`, `nil` when `win.tab == nil`. Matches the docs' worked example.
- Status: one segment `{ text = basename(cwd), tone = "muted" }`, `nil` for empty cwd.
- Parity: `scripts/check-parity.sh` checks that every `--name` declared inside the
  live theme's `:root` blocks (`theme/2026-dark.css` lines 3-190 and 208-222) appears
  in the plugin's dark block with the same value, normalized for `!important` and
  whitespace. Element-scoped duplicates (the ask card's `--accent*`, `nav.ft`, tool
  heads) are excluded.
- `program_icon`: a small map, every icon a documented name; each call wrapped in
  `pcall` so one bad entry logs instead of failing the plugin.

## Left to builder
Remaining tab-strip selectors (from the rendered UI); icon map contents; Luau test
runner choice.

## Risks
Selector drift across Tern versions (built on 0.9.41; the web docs already lag it,
see status segments); three palette copies (live theme, repo theme, plugin)
drifting; programs' colors regressed versus the CSS theme.
