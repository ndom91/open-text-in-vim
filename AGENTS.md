# AGENTS.md

Orientation for AI agents (and humans) working on this repo.

## What this is

A macOS **file handler** that opens text/code files in **a configurable program inside the user's
already-running Herdr + terminal session** — not a fresh editor per file. It's an
AppleScript droplet (`OpenInVim.app`) plus helper scripts.

It is **not** a URL-scheme handler. The `Info.plist` has no `CFBundleURLTypes`;
integration is file-association via the AppleScript `on open` handler.

## How it works

`src/main.applescript` (`on open theFiles`) and the bundled
`src/open-in-herdr` helper, per file:
1. `POSIX path` of the file + `dirname`.
2. Create a focused tab in the configured Herdr session's current workspace.
   The session defaults to `default`; `~/.config/open-in-vim/config.yaml` can override it.
3. Run the configured program (default `nvim`) with the file path in the new tab,
   with the file's directory as its cwd.
4. Focus the configured terminal app (`Ghostty` by default).

## Layout

```
build.sh                 osacompile + Info.plist patch -> OpenInVim.app
update.sh                build and install, preserving previous app backups
set-default-handler.sh   duti-based default-app registration
src/main.applescript     droplet source (Herdr + nvim + terminal)
src/open-in-herdr        bundled helper for configuration and Herdr commands
src/read-config.rb       safe YAML configuration parser
src/doctypes.plist       "associate all files" document-types fragment
src/OpenInVim.icns       app icon generated from src/OpenInVim.svg
src/OpenInVim.svg        editable app icon
config.example.yaml      example user configuration
bin/open-in-vim          standalone no-Herdr variant
tests/test_scripts.py    isolated helper and update tests
```

## Build / run

- `./build.sh` — `osacompile` compiles `src/main.applescript` → `OpenInVim.app`,
  then patches `Info.plist`: replaces `CFBundleDocumentTypes` from
  `src/doctypes.plist` (associate all files) and sets
  `CFBundleIdentifier=local.open-in-vim`, bundles the helper, and ad hoc signs
  the finished app.
- Install: `mv OpenInVim.app ~/Applications/`.
- Update: `./update.sh` builds before moving the installed app to
  `~/Applications/OpenInVim.app.bak` (or an unused numbered suffix), then
  installs the new build. If installation fails, it attempts to restore the backup.
- `./set-default-handler.sh` — `duti` sets OpenInVim as default for the `EXTS`
  list. Needs `brew install duti`; runs `lsregister -f` first.
- `bin/open-in-vim <file>` — simpler variant: `ghostty -e vim`, no Herdr.

## Key facts & constraints

- **`OpenInVim.app` is a build artifact** — git-ignored, never commit it.
  Source of truth is `src/`. Rebuild anywhere with `./build.sh`.
- **Executable paths**: `herdr_path` in `~/.config/open-in-vim/config.yaml`
  overrides the Herdr executable; otherwise the droplet resolves it from its
  `PATH`, falling back to `~/.local/bin/herdr`. It resolves the program from the
  Herdr tab's shell `PATH`, falling back to `/opt/homebrew/bin/nvim` for `nvim`.
  Finder's `PATH` may differ from an
  interactive shell's. `bin/open-in-vim` hardcodes `/Applications/Ghostty.app/...`.
- `config.yaml` accepts `session`, `terminal`, `herdr_path`, and `program` as non-empty
  single-line strings. It is parsed by macOS's `/usr/bin/ruby` with safe YAML
  loading. Settings are read per file open. An empty YAML document is allowed;
  invalid settings are errors. Herdr and terminal failures show a dialog. If
  the program is missing, the tab reports the error and starts an interactive shell.
- The command sent to Herdr starts with a space to avoid shell history when
  configured to ignore it (Bash `HISTCONTROL=ignorespace` or Zsh
  `HIST_IGNORE_SPACE`); Atuin filtering depends on its configuration.
- `set-default-handler.sh` reports failures and exits nonzero if any extension
  cannot be registered. Check an association with `duti -x txt` and adjust its
  `EXTS` list as needed.
- **The bundle id `local.open-in-vim` is a contract** between `build.sh` (sets it)
  and `set-default-handler.sh` (targets it). Change both together.
- Requires the target Herdr session to be running; the droplet aborts otherwise.
- `osacompile` writes a stub `Info.plist` associated only with `.scpt` — the
  `plutil -replace` step in `build.sh` is what makes it a general file handler.
- `src/OpenInVim.icns` is the app icon. Its editable source is
  `src/OpenInVim.svg`. The build removes `CFBundleIconName` so
  the droplet's default asset catalog icon does not override it.

## Conventions

- Use two spaces for indentation, as configured in `.editorconfig`.
- Keep `main.applescript` faithful to the deployed behavior; it's the spec.
- Public repo — no secrets, no `/Users/<name>` absolute paths, no personal data.
  Use `~` / `$HOME` / tool install paths only.

## Verify a change

1. `./build.sh` → `OpenInVim.app` builds clean.
2. `plutil -p OpenInVim.app/Contents/Info.plist` → `CFBundleDocumentTypes`
   present, `CFBundleIdentifier=local.open-in-vim`.
3. `codesign --verify --deep --strict OpenInVim.app` → signature valid.
4. `python3 -m unittest discover -s tests` → isolated script tests pass.
5. `bash -n build.sh update.sh set-default-handler.sh bin/open-in-vim` and
   `sh -n src/open-in-herdr` → syntax OK.
6. End-to-end: install to `~/Applications`, open a `.txt` → new Herdr tab with
   the configured program on the file, the configured terminal focused.
