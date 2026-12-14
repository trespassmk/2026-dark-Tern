# dark-2026

2026 Dark for Tern as a plugin. Built and checked against Tern **0.9.56**.

```sh
tern plugin install github.com/trespassmk/2026-dark-Tern/plugin
```

Then select Tern's built-in **Dark** theme (`theme_dark: "dark"`). See the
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
- Every rule is gated on `[data-theme='dark']`. The light appearance is left alone.
- Text selection (`::selection`) takes the accent ink on a blue wash, inside the
  same normal-contrast block. Tern applies only the colors of `::selection`, and
  terminal cells may not take them.
- Tab rules are scoped to `#tabbar .tb-tabs > [role='tab']`; the status bar is
  `#widgetbar`. These selectors come from Tern's rendered DOM, not a documented
  contract, and can change between versions.

Inspected on Tern 0.9.56 (live window and headless session, dark theme): the tab strip is
`nav#tabbar > div.tb-in > div.tb-tabs.kit-tabs > button.tt.kit-tab[role='tab']`;
the active tab also has `.on` and `aria-selected='true'`. `[role='tab']` also
matches the session tab and `button.tn-pl-scope.kit-tab`, which is why the rules
are scoped to `#tabbar .tb-tabs`. The active top edge is an inset `box-shadow`,
so it follows the tab's rounded corners. The status bar is
`footer#widgetbar > div.wg-row` and stays hidden while no widgets are placed.

### Formatters

| Slot           | Result                                                                                     |
| -------------- | ------------------------------------------------------------------------------------------ |
| `tab_title`    | `<dir> · <program>`, with ` (<n>)` when the tab has more than one pane; `nil` for a named tab |
| `window_title` | `<space> — <tab>`; `nil` when the window has no tab                                         |
| `status`       | One muted segment with the current directory's name; `nil` for an empty cwd                |

An empty cwd shows as `~`. Directory names split on both `/` and `\`, because
Tern reports Windows paths with backslashes. The segment appears only while the
status bar holds the `status` widget (`widgets classic`).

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
