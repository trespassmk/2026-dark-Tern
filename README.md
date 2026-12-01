# 2026 Dark for Tern

> The window is `#191a1b`. The page inside it is `#121314`.
> Seven steps in every channel — and the whole theme follows from that.

![2026 Dark in Tern](assets/2026-dark-window.png)

A dark theme for [Tern](https://stencil.so/tern) that ports VS Code's
**2026 Dark** palette to Tern's CSS theme layer: window chrome, the terminal
grid and ANSI palette, the file editor, and omp's chat, Markdown, diff and
status-line colors. Dark only; the light appearance stays whatever Tern uses.

One CSS file. No Lua, no plugin, no runtime.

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

Built and checked against Tern **0.9.41** on Windows. Tern's `--tn-*` and
`--ed-*` variables are version-sensitive implementation channels; the theme
also uses Tern's documented `--tv-*`, `--tk-*`, `--omp-*` and `--ansi*`
families.

The theme is dark-only. It sets `color-scheme: dark` and does not fill the
light slot. Its ANSI colors are VS Code's default terminal palette, a separate
registry from the workbench colors.

## See also

- [Tern custom themes](https://docs.stencil.so/tern/guides/themes.html)
- [Tern CSS variables](https://docs.stencil.so/tern/styles/variables.html)

## License

MIT. Palette values derive from VS Code's Dark Modern theme, which is MIT
licensed. See [LICENSE](LICENSE).
