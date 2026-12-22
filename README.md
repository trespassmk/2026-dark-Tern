# 2026 Dark for Tern

> The window is `#191a1b`. The page inside it is `#121314`.
> Seven steps in every channel — and the whole theme follows from that.

![2026 Dark syntax colors in Tern’s editor](assets/2026-dark-window.png)

A dark look for [Tern](https://stencil.so/tern) that ports VS Code's
**Dark 2026** theme (`2026-dark.json`; internal name `2026 Dark`): window
chrome, the terminal grid and ANSI palette, the file editor, and omp's chat,
Markdown, diff and status-line colors. Dark only; the light appearance stays
whatever Tern uses.

It ships two ways:

- **Plugin** (`plugin/`, recommended): the full palette over Tern's dark
  appearance (Tern 0.9.60's default built-in dark look is **Titanium**,
  `theme_dark: "titanium"`), plus tab and status-bar styling, tab and window
  titles, a status segment, and program icons.
- **CSS theme** (`theme/2026-dark.css`): the palette alone, as one CSS file,
  selectable as `2026-dark`. No Lua, no runtime.

## Why this one

I've been a dark theme person since the first ones showed up. The moment
an app let me switch, I switched. Never looked back.

Then VS Code showed me Dark 2026 and, honestly, I was blown away.
Not the "oh, nice colors" kind of love. The soft grey sidebar.
The editor sitting one shade deeper, like paper on a desk.
That single calm blue, nothing shouting. It made me want to sit down and work.

I never thought a theme could change how a day feels, but it does.
A bit of motivation, a bit of calm, and on the good days a bit of inspiration.

## The room and the page

Most dark themes flatten everything to one black. 2026 Dark keeps VS Code's
two-step: the sidebar is `#191a1b`, the editor is `#121314`. The file tree
reads as chrome; the editor reads as paper. The accent is a flat steel blue
(`#3994bc` for focus, `#297aa0` for fills), never a gradient.

The CSS is annotated with where each color came from — a VS Code key, a token
scope, or the terminal default. No invented hues; the few places where one
Tern token has to stand in for several VS Code scopes are called out where
they happen. The file is meant to be read, not just pasted.

## Install

### Plugin

```sh
tern plugin install github.com/trespassmk/2026-dark-Tern/plugin
```

Then select a dark theme: Tern 0.9.60's default built-in dark look is
**Titanium** (`theme_dark: "titanium"`; there is no `dark` theme id). The plugin
paints its palette over the selected dark theme's variables; it is not a theme
of its own and does not appear in the picker. The status segment (the current
directory's name) shows while the widget bar holds the **Plugin segments**
(`status`) widget; `widgets classic` places it. Remove it with `tern plugin
remove dark-2026`.

To work on it in place, use `tern plugin link plugin`, then `tern plugin
reload` after each change.

**What you give up versus the CSS theme.** Tern takes the colors that programs
query (OSC 4, 10, 11 and 12) and the theme-picker swatch only from the selected
theme's theme-level values (a CSS theme supplies them through bare `:root`
rules). With the plugin they stay the built-in theme's values (Titanium's by
default), so programs that ask for the background or foreground see Tern's, not
2026 Dark's. If you need those, use the CSS theme.

You can also keep the CSS theme selected with the plugin installed. Tern loads
a CSS theme's sheet after every plugin sheet and counts each of its declarations
as `!important`, so the theme's palette wins per declaration; only an inline
`!important` beats it. The plugin still adds what the theme is silent on: tab and
status-bar styling, titles and icons.

### CSS theme

Copy `theme/2026-dark.css` into Tern's themes folder, then pick
**2026-dark**.

**Windows (PowerShell)**

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\Tern\themes" | Out-Null
Copy-Item theme/2026-dark.css "$env:APPDATA\Tern\themes\"
```

**macOS**

```sh
mkdir -p "$HOME/Library/Application Support/Tern/themes"
cp theme/2026-dark.css "$HOME/Library/Application Support/Tern/themes/"
```

**Linux**

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/tern/themes"
cp theme/2026-dark.css "${XDG_CONFIG_HOME:-$HOME/.config}/tern/themes/"
```

Settings › Advanced shows the exact themes folder if your Tern install uses a
different one. Select the theme in **Settings › Appearance › Theme**, or in
the theme picker (`Ctrl+Shift+M`; `⌃⌘T` on macOS). Tern watches the folder, so
edits apply within about a second. Remove the file to uninstall.

## What it paints

| Area          | What you get                                                                                                |
| ------------- | ----------------------------------------------------------------------------------------------------------- |
| Window chrome | sidebar `#191a1b`, popovers and cards `#202122`, flat steel-blue accent                                     |
| Terminal      | background `#191a1b`, foreground `#cccccc`, VS Code's 16 terminal ANSI defaults, selection and search marks |
| File editor   | VS Code 2026 Dark syntax colors, selection, gutter marks, diagnostics and git colors                        |
| omp           | chat and Markdown tokens, diffs, thinking levels, status-line segments, accent tool names                   |

The terminal background matches VS Code's `terminal.background` `#191a1b`; the
editor stays one step deeper at `#121314`.

## The palette

| Role                             | Value     |
| -------------------------------- | --------- |
| Window / sidebar                 | `#191a1b` |
| Editor                           | `#121314` |
| Terminal                         | `#191a1b` |
| Popovers, cards, raised controls | `#202122` |
| Focus ring                       | `#3994bcb3` |
| Button fill                      | `#297aa0` |
| Sidebar text                     | `#bfbfbf` |
| Editor text                      | `#bbbebf` |
| omp tool names                   | `#fa855e` |

`#fa855e` for omp tool names is a color chosen by the user from the VS Code
2026 Dark reference; it is intentionally separate from the steel-blue `--accent`
`#3994bc`.

## Compatibility

The v1.2.0 stylesheets target Tern **0.9.60** (`ce4a63c`) and the documented
omp text-token contract, with omp **19.7.1** as the schema reference. Headless
CSS loading and computed-color checks cover the dark editor/sidebar and
plugin isolation in light and high contrast. Real-window appearance and
platform glass remain **[UNVERIFIED]**.

Tern's `--tn-*`, `--ed-*` and `.ft` selectors are version-sensitive internal
channels; the theme also uses Tern's documented `--tv-*`, `--tk-*`, `--omp-*`
and `--ansi*` families. In 0.9.60, `--omp-*` covers the documented text-token
subset only (omp fills ending in `Bg` are ignored). A CSS theme's bare `:root`
values are used as written, without the legibility changes Tern applies to omp
JSON themes, so the palette supplies its own contrast.

The fidelity limits come from the source material. VS Code's Dark 2026 is a
JSONC overlay on Dark Modern, Dark+ and Dark (Visual Studio); it inherits 33
color keys and 65 TextMate rules it does not restate. Tern's CSS theme layer has
no TextMate scope engine: it exposes flat `--tk-*` syntax tokens and omp text
tokens, so several VS Code scopes collapse into one token. The theme uses
`#b5cea8` for numbers (VS Code's effective inherited `constant.numeric`) and
`#79c0ff` for generic constants; scopes that VS Code resolves by specificity
cannot all be reproduced. Tern's glass and surface materials also have no direct
VS Code equivalent and stay native.

The theme is dark-only. It sets `color-scheme: dark` and does not fill the light
slot. Its ANSI colors are VS Code's default terminal palette, a separate registry
from the workbench colors.

The plugin is dark-only too: every palette rule is gated on
`[data-theme='dark']`, and its `!important` declarations apply only in normal
contrast, so Tern's high-contrast shades still win. Its selectors for tabs and
the status bar follow Tern's rendered DOM, which can change between versions.
Plugin details: [`plugin/README.md`](plugin/README.md).

**Status.** Latest release: `v1.2.0`. It updates the palette for Tern 0.9.60,
replaces legacy surface tokens with `--bg-*`, `--fill-*`, selection and
semantic-hue roles, and leaves Reader's user-message wrapper unpainted. A CSS
theme is still required for matching OSC color replies and picker swatches;
plugin CSS alone cannot supply those.

## See also

- [Tern custom themes](https://docs.stencil.so/tern/guides/themes.html)
- [Tern CSS variables](https://docs.stencil.so/tern/styles/variables.html)
- [Tern documentation](https://docs.stencil.so/tern/)
- [VS Code Dark 2026 palette](https://github.com/microsoft/vscode/blob/3891537b02/extensions/theme-defaults/themes/2026-dark.json)
- [omp theme schema](https://github.com/can1357/oh-my-pi/blob/v19.7.1/packages/tui/src/theme/schema.ts)

## License

MIT. Palette values derive from VS Code's Dark 2026 theme, which is MIT licensed
and includes Dark Modern as a base layer. See [LICENSE](LICENSE) and
[NOTICE](NOTICE).
