# open-text-in-vim

Open any text file in **Neovim inside your existing terminal + Herdr session**.

Double-click a file in Finder (or set OpenInVim as the default app for text/code
extensions) and it opens as a new Herdr tab running `nvim`, in your already-running
terminal session — instead of spawning a fresh editor every time.

It's a small AppleScript droplet registered as a file handler. On open it:

1. resolves the file's path and directory,
2. creates a focused tab in the current workspace of the configured Herdr session,
3. runs `nvim <file>` in that tab, with the file's directory as its working directory,
4. brings the configured terminal app to the front (Ghostty by default).

## Requirements

- A terminal app, such as [Ghostty](https://ghostty.org/)
- [Neovim](https://neovim.io/)
- [Herdr](https://herdr.dev/) with the target session running
- macOS with `osacompile` (ships with the OS)
- [`duti`](https://github.com/moretension/duti) — only for `set-default-handler.sh`
  (`brew install duti`)

> **Executable paths:** the droplet looks for `herdr` on its `PATH`, falling
> back to `~/.local/bin/herdr`. Neovim is resolved from the new Herdr tab's
> shell `PATH`, falling back to `/opt/homebrew/bin/nvim`. Finder-launched apps
> generally don't inherit your shell's `PATH`, so a Herdr installation outside
> the app's `PATH` and the fallback location can be configured as described below.
> The Neovim command starts with a space to avoid shell history when configured
> to ignore such commands (for example, `HISTCONTROL=ignorespace` in Bash or
> `setopt HIST_IGNORE_SPACE` in Zsh). Atuin's history filters may also need
> configuration.

## Install

```bash
./build.sh                      # osacompile -> OpenInVim.app
mv OpenInVim.app ~/Applications/
```

The compiled `.app` is a build artifact and is git-ignored — rebuild it anywhere
from source with `./build.sh`. If an app is already installed, use the update
script below instead of `mv`.

## Update

```bash
./update.sh
```

This builds the app, backs up the installed copy as
`~/Applications/OpenInVim.app.bak`, and installs the new build. Existing
backups are preserved with numbered suffixes (`.bak.1`, `.bak.2`, etc.); the
script prints the backup path for each update. If installation fails after the
backup is made, the previous app remains at that path and can be moved back to
`~/Applications/OpenInVim.app`.

## Choose a Herdr session

By default, OpenInVim targets Herdr's `default` session. To use a named session,
put its name in `~/.config/open-in-vim/session`, for example:

```bash
mkdir -p ~/.config/open-in-vim
printf '%s\n' 'Plain' > ~/.config/open-in-vim/session
```

The target session must already be running. Delete the config file to return to
the default session; an empty config file is an error. The file is read each
time a file is opened, so changing it doesn't require a rebuild. A config file
is used instead of a `.zshrc` variable because Finder-launched apps don't
normally inherit shell configuration.

## Configure the terminal and Herdr path

OpenInVim focuses Ghostty by default. To use another terminal app, write its
macOS application name (or full app path) to the terminal config file:

```bash
mkdir -p ~/.config/open-in-vim
printf '%s\n' 'Terminal' > ~/.config/open-in-vim/terminal
```

If Herdr is not found on the app's `PATH` or at `~/.local/bin/herdr`, set its
full executable path:

```bash
herdr_path=$(command -v herdr) && printf '%s\n' "$herdr_path" > ~/.config/open-in-vim/herdr-path
```

Create the config directory first if needed. The command above uses your current
shell's `PATH`; check the resulting file if Herdr isn't available there. Both
files are read on each open. Remove either file to restore its default; an
empty file is an error.

Errors opening the Herdr tab or focusing the terminal appear in a dialog. If
Neovim cannot be found in the tab's shell `PATH` or at its fallback path, an
error appears in the tab instead.

## Set as default for text/code files

```bash
./set-default-handler.sh        # requires duti
```

Makes OpenInVim the default for a broad list of extensions (txt, md, json, yaml,
sh, js, ts, py, go, rs, c, …). Edit the `EXTS` list in the script to taste.
Extensions with no registered UTI on your system are skipped. Verify one:

```bash
duti -x txt                     # should report OpenInVim
```

Or set it per file: right-click → Open With → Other → OpenInVim → "Always Open With".

## Simpler variant (no Herdr)

`bin/open-in-vim` just opens vim in a fresh Ghostty window — no Herdr integration:

```bash
bin/open-in-vim path/to/file
```

Use it when you don't want the file landing in your Herdr session.

> Contributing or using an AI agent on this repo? See [AGENTS.md](AGENTS.md) for
> architecture, build steps, and constraints.

## License

MIT
