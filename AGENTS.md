# Repository Instructions

## Scope

This repository documents and maintains the Tern `2026-dark` theme.

## Source of truth

- Official theme reference: `docs/theme-official.md`
- VS Code reference palette: `docs/2026-dark-reference.json`
- Tern theme: `theme/2026-dark.css`

## Theme changes

- Read `docs/theme-official.md` before changing theme variables.
- Prefer official stable Tern variables documented there.
- Do not invent variables and expect Tern to consume them.
- Treat `--tn-*` and `--ed-*` variables as version-sensitive implementation channels.
- Do not use omp `…Bg` tokens such as `customMessageBg`, `toolPendingBg`, or `statusLineBg` as Tern surface overrides; Tern ignores them for fills.
- Preserve the sidebar/editor surface distinction from the 2026 Dark reference:
  - Sidebar/panel: `#191a1b`
  - Main editor: `#121314` where the applicable Tern editor surface supports it
  - Sidebar text: `#bfbfbf`
  - Editor text: `#bbbebf`
- Before changing theme surfaces, make a timestamped backup of the active CSS file.
- Keep theme files read-only when the task is documentation, comparison, or audit-only.

### Test-fork workflow (required for every theme change)

Every theme edit, experiment, or test begins as a copy of the live theme, not as an in-place edit:

1. Fork the active theme:
   - Source: `C:\Users\trespass\AppData\Roaming\Tern\themes\2026-dark.css`
   - Fork: `C:\Users\trespass\AppData\Roaming\Tern\themes\2026-dark-test.css`

   ```bash
   cp "$APPDATA/Tern/themes/2026-dark.css" "$APPDATA/Tern/themes/2026-dark-test.css"
   ```

2. Make every change in `2026-dark-test.css` only. Leave `2026-dark.css` untouched until the human has reviewed the difference.
3. Show the difference for human review:

   ```bash
   git diff --no-index -- "$APPDATA/Tern/themes/2026-dark.css" "$APPDATA/Tern/themes/2026-dark-test.css"
   ```

4. Land only after the human approves that diff:
   - Take the timestamped backup required above.
   - Apply the reviewed declarations to `2026-dark.css`.
   - Mirror the same declarations into `theme/2026-dark.css`, then re-check repo/live declaration parity.
   - Delete `2026-dark-test.css`, or replace it with a copy of the landed file, so it cannot be mistaken for live state.
5. If `2026-dark.css` and `theme/2026-dark.css` differ when forking, report the drift and reconcile before editing. The live file is the fork source; the repo copy remains the committed record.

Never commit `2026-dark-test.css`, never leave `2026-dark.css` half-edited, and do not change the user's active theme selection; previewing the fork is the human's call.

## Documentation

- Keep `docs/theme-official.md` aligned with the official Tern documentation at `https://docs.stencil.so/tern/`.
- Cite official source URLs for documented behavior.
- Distinguish official stable variables from local/internal mappings and repository-specific choices.
- Do not claim a theme is live or visually verified without checking the active Tern setting and observing the rendered UI.

## Verification

After documentation edits:

```text
- Check Markdown structure and balanced code fences.
- Check required official source links.
- Check that documented variable families remain complete.
```

After theme edits:

```text
- Check CSS syntax and variable names.
- Confirm the active theme selection in Tern settings.
- Allow the theme watcher to reload, then visually inspect the affected surface.
```

## Editing boundaries

- Do not modify `docs/2026-dark-reference.json` unless explicitly requested.
- Do not modify backups unless explicitly requested.
- Avoid unrelated formatting changes.
