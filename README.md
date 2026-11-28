<div>
  <h1><img src="src/OpenInVim.svg" alt="" width="64" height="64" align="absmiddle"> open-text-in-vim</h1>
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
change these settings, copy the example configuration:

```bash
mkdir -p ~/.config/open-in-vim
cp -n config.example.yaml ~/.config/open-in-vim/config.yaml
```

Edit `~/.config/open-in-vim/config.yaml` and change the values you need.
Set `session` to your Herdr session name and `terminal` to your terminal app's
name or full app path. If OpenInVim can't find Herdr, uncomment `herdr_path`
and set it to the full path shown by `command -v herdr`. The copy command
leaves an existing config file untouched.

All settings are optional and take effect the next time you open a file.

## Update

Run `./update.sh` again to build and install the latest version. The script
keeps a backup of the previous app in `~/Applications` and prints its location.

For implementation and troubleshooting details, see [AGENTS.md](AGENTS.md).

## License

MIT
