# dark-2026

2026 Dark for Tern as a plugin, rebuilt from the pinned VS Code Dark 2026
source (`2026-dark.json` at `3891537b02`) for the Tern **1.0.2** contract.
Version **v1.2.0** updates the palette for the Tern theme contract (re-audited
against Tern 1.0.2) and fixes Reader user-message backgrounds.

```sh
tern plugin install github.com/trespassmk/2026-dark-Tern/plugin
```

Then select a dark theme: Tern 1.0.2's default built-in dark look is
**Titanium** (`theme_dark: "titanium"`; the Classic theme's `dark` look has id
`classic`, so there is no `dark` theme id). The plugin paints its palette over
the selected dark theme's variables. See the
[repository README](../README.md) for what the plugin gives up compared with the
CSS theme (programs' OSC colors and the picker swatch).

## What it does

| File               | Role                                                                                            |
| ------------------ | ----------------------------------------------------------------------------------------------- |
| `plugin.toml`      | Manifest: id `dark-2026`, `schema = 1`, `window = "window.luau"`, `styles = ["chrome.css"]`     |
| `chrome.css`       | The 2026 Dark palette, tab-strip and status-bar styling                                          |
| `window.luau`      | Registers the `tab_title`, `window_title` and `status` formatters and the program icons          |
| `lib/titles.luau`  | The formatters as pure functions, so they can be tested outside Tern                             |

### Stylesheet

- The palette is `!important` because built-in themes set their variables inline
  on the root element. The `!important` declarations sit inside
  `@media (prefers-contrast: no-preference)`, so Tern's high-contrast shades win.
- Tern's flat syntax tokens use `#b5cea8` for numbers (VS Code's effective
  inherited `constant.numeric`) and `#79c0ff` for generic constants; scopes that
  VS Code resolves by specificity cannot all be reproduced.
- Every rule is gated on `[data-theme='dark']`. The light appearance is left alone.
- omp tool headings (Bash, Read, Edit, etc.) use `#fa855e`, a color chosen by
  the user from the VS Code 2026 Dark reference, via `--omp-toolTitle: #fa855e`
  and the scoped `[data-theme='dark'] .sf-tool-title` rule (Reader/Spine tool
  heads otherwise use `--t1`); keep this value unless the user changes the
  selected tool-title color.
- Text selection (`::selection`) uses white text on a blue wash, inside the
  same normal-contrast block. Tern applies only the colors of `::selection`, and
  terminal cells may not take them.
- Tab rules are scoped to `#tabbar .tb-tabs > [role='tab']`; the status bar is
  `#widgetbar`. These selectors come from Tern's rendered DOM, not a documented
  contract, and can change between versions. The status-segment selector
  `#widgetbar .wg-seg[data-plugin='<plugin>']` is documented in the 1.0.2
  `guides/chrome`; the tab-strip DOM below is an observation, not a contract.
- A CSS theme builds on omp's default look unless `@import` names a base; its
  sheet loads after every plugin sheet and wins per declaration (1.0.2
  `guides/themes`, `styles/index`), with every declaration counting as
  `!important`; only inline `!important` beats it. Keeping the CSS theme
  selected while the plugin is installed therefore keeps the theme's palette,
  while the plugin adds what the theme is silent on.

Observed on Tern 0.9.56 (live window and headless session, dark theme): the tab strip is
`nav#tabbar > div.tb-in > div.tb-tabs.kit-tabs > button.tt.kit-tab[role='tab']`;
the active tab also has `.on` and `aria-selected='true'`. `[role='tab']` also
matches the session tab and `button.tn-pl-scope.kit-tab`, which is why the rules
are scoped to `#tabbar .tb-tabs`. The active top edge is an inset `box-shadow`,
so it follows the tab's rounded corners. The status bar is
`footer#widgetbar > div.wg-row` and stays hidden while no widgets are placed.
Re-checked on Tern 1.0.2 (`2d7f515`, live window, dark theme): the same tab
strip structure matched, and the tab, file-tree and `.sf-tool-title` rules
computed to the expected colors.

Tern 0.9.60 (`ce4a63c`) headless checks covered stylesheet parsing, editor and
sidebar colors, and plugin isolation in light and high contrast; the Tern 1.0.2
live window re-checked the tab strip, file tree and tool-title colors. The
status segment hook is documented in `guides/chrome`; the tab-strip hook remains
version-sensitive. Real-window appearance, native glass and the rendered
formatter segments remain **[UNVERIFIED]**.

### Formatters

| Slot           | Result                                                                                     |
| -------------- | ------------------------------------------------------------------------------------------ |
| `tab_title`    | `<dir> · <program>`, with ` (<n>)` when the tab has more than one pane; `nil` for a named tab |
| `window_title` | `<space> — <tab>`; `nil` when the window has no tab                                         |
| `status`       | One muted segment with the current directory's name; `nil` for an empty cwd                |

An empty cwd shows as `~`. Directory names split on both `/` and `\`, because
Tern reports Windows paths with backslashes. The segment appears only while the
status bar holds the **Plugin segments** (`status`) widget (`widgets classic`
places it).

### Program icons

`window.luau` maps programs such as `git`, `ssh`, `make` and `tmux` to icon
names from the documented set. Each call is wrapped in `pcall`, so one bad name
logs a warning and does not stop the plugin from loading.

## Development

```sh
tern plugin link plugin      # use the package in place
tern plugin reload           # expect no "failed:"; the list line ends "ready"
tern plugin unlink dark-2026 # when done; `tern plugin install` also replaces a link
```

Tests and scripts live outside this folder (`tests/`, `scripts/`) because the
whole package is copied on install and watched by Tern.

- `luau tests/titles_test.luau` runs the formatter tests.
- `scripts/check-parity.sh` checks that the plugin's palette still matches
  `theme/2026-dark.css`; `tests/check_parity_test.sh` tests that script.
- `tests/chrome_contrast_test.sh` checks that tab and status rules stay inside
  the `no-preference` block, so high contrast keeps Tern's shades.
