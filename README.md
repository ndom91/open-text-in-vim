<div>
  <h1><img src="designs/05-file-to-terminal.svg" alt="" width="64" height="64" align="absmiddle"> open-text-in-vim</h1>
</div>

Open files from Finder in Neovim, in a new tab in your existing Herdr session.
OpenInVim then brings your terminal to the front.

## Requirements

- macOS
- [Neovim](https://neovim.io/)
- [Herdr](https://herdr.dev/), with your chosen session running
- A terminal app, such as [Ghostty](https://ghostty.org/)

## Install

From this repository, run:

```bash
./update.sh
```

This builds OpenInVim and installs it in `~/Applications`.

To open a file, right-click it in Finder and choose **Open With > OpenInVim**.
You can also set OpenInVim as the default app for a file type in Finder.

To make it the default for a range of text and code files, install
[`duti`](https://github.com/moretension/duti) and run:

```bash
brew install duti
./set-default-handler.sh
```

The script reports any file types it could not register.

## Configuration

OpenInVim uses Herdr's `default` session and focuses Ghostty by default. To
change either setting, create the configuration directory:

```bash
mkdir -p ~/.config/open-in-vim
```

To use a named Herdr session, replace `Plain` with your session name:

```bash
printf '%s\n' 'Plain' > ~/.config/open-in-vim/session
```

To focus a different terminal, use its macOS app name or full app path:

```bash
printf '%s\n' 'Terminal' > ~/.config/open-in-vim/terminal
```

If OpenInVim can't find Herdr, tell it where Herdr is installed:

```bash
herdr_path=$(command -v herdr) && printf '%s\n' "$herdr_path" > ~/.config/open-in-vim/herdr-path
```

These settings take effect the next time you open a file. Remove a setting's
file to return to the default.

## Update

Run `./update.sh` again to build and install the latest version. The script
keeps a backup of the previous app in `~/Applications` and prints its location.

For implementation and troubleshooting details, see [AGENTS.md](AGENTS.md).

## License

MIT
