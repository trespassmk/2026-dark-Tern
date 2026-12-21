# 2026 Dark for Tern

> The window is `#191a1b`. The page inside it is `#121314`.
> Seven steps in every channel — and the whole theme follows from that.

![2026 Dark syntax colors in Tern’s editor](assets/2026-dark-window.png)

A dark look for [Tern](https://stencil.so/tern) that ports VS Code's
**2026 Dark** palette: window chrome, the terminal grid and ANSI palette, the
file editor, and omp's chat, Markdown, diff and status-line colors. Dark only;
the light appearance stays whatever Tern uses.

It ships two ways:

- **Plugin** (`plugin/`, recommended): the full palette over Tern's built-in
  `dark` theme, plus tab and status-bar styling, tab and window titles, a
  status segment, and program icons.
- **CSS theme** (`theme/2026-dark.css`): the palette alone, as one CSS file,
  selectable as `2026-dark`. No Lua, no runtime.

## Why this one

I've been a dark theme person since the first ones showed up. The moment
an app let me switch, I switched. Never looked back.

Then VS Code showed me 2026 Dark Modern and, honestly, I was blown away.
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

Then select Tern's built-in **Dark** theme (`dark`) in **Settings › Appearance
› Theme**. The plugin repaints that theme; it is not a theme of its own and
does not appear in the picker. The status segment (the current directory's
name) shows only while the status bar holds the `status` widget; `widgets
classic` places it. Remove it with `tern plugin remove dark-2026`.

To work on it in place, use `tern plugin link plugin`, then `tern plugin
reload` after each change.

**What you give up versus the CSS theme.** Tern takes the colors that programs
query (OSC 4, 10, 11 and 12) and the theme-picker swatch only from a CSS
theme. With the plugin they stay the stock `dark` values, so programs that ask
for the background or foreground see Tern's, not 2026 Dark's. If you need
those, use the CSS theme.

You can also keep the CSS theme selected with the plugin installed. A CSS theme
beats every plugin sheet per declaration, so the theme's palette wins and the
plugin adds only what the theme is silent on: tab and status-bar styling, titles
and icons.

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
| Terminal      | background `#121314`, foreground `#cccccc`, VS Code's 16 terminal ANSI defaults, selection and search marks |
| File editor   | VS Code 2026 Dark syntax colors, selection, gutter marks, diagnostics and git colors                        |
| omp           | chat and Markdown tokens, diffs, thinking levels, status-line segments                                      |

## The palette

| Role                             | Value     |
| -------------------------------- | --------- |
| Window / sidebar                 | `#191a1b` |
| Editor / terminal                | `#121314` |
| Popovers, cards, raised controls | `#202122` |
| Focus ring                       | `#3994bc` |
| Button fill                      | `#297aa0` |
| Sidebar text                     | `#bfbfbf` |
| Editor text                      | `#bbbebf` |

## Compatibility

Built and checked against Tern **0.9.56** on Windows. Tern's `--tn-*` and
`--ed-*` variables are version-sensitive implementation channels; the theme
also uses Tern's documented `--tv-*`, `--tk-*`, `--omp-*` and `--ansi*`
families.

The theme is dark-only. It sets `color-scheme: dark` and does not fill the
light slot. Its ANSI colors are VS Code's default terminal palette, a separate
registry from the workbench colors.

The plugin is dark-only too: every palette rule is gated on
`[data-theme='dark']`, and its `!important` declarations apply only in normal
contrast, so Tern's high-contrast shades still win. Its selectors for tabs and
the status bar follow Tern's rendered DOM, which can change between versions.
Plugin details: [`plugin/README.md`](plugin/README.md).

**Status.** `v1.1.0`. The formatters, the manifest and the palette parity are
tested; `tern plugin install` from GitHub loads and reports `ready`. The tab and
status-bar selectors were inspected on a headless Tern session. The palette over
the built-in `dark` theme has not yet been checked in a real window. `v1.1.0`
adds the plugin to this repository; `v1.0.0` was the CSS theme alone. Open an
issue if a rule doesn't match what you see.

## See also

- [Tern custom themes](https://docs.stencil.so/tern/guides/themes.html)
- [Tern CSS variables](https://docs.stencil.so/tern/styles/variables.html)
- [Tern documentation](https://docs.stencil.so/tern/)
- [VS Code Dark 2026 palette](https://github.com/microsoft/vscode/blob/3891537b02/extensions/theme-defaults/themes/2026-dark.json)
- [omp theme schema](https://github.com/can1357/oh-my-pi/blob/v19.7.1/packages/tui/src/theme/schema.ts)

## License

MIT. Palette values derive from VS Code's Dark Modern theme, which is MIT
licensed. See [LICENSE](LICENSE).
