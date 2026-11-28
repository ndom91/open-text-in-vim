<div>
  <h1><img src="src/OpenInVim.svg" alt="" width="64" height="64" align="absmiddle"> open-text-in-vim</h1>
</div>

Open files from Finder in Neovim (or another program), in a new tab in your
existing Herdr session. OpenInVim then brings your terminal to the front.

## Requirements

- macOS
- [Neovim](https://neovim.io/) or another terminal program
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

The script reports any file types it could not register. It does not change
the default app for HTML files.

## Configuration

OpenInVim uses Herdr's `default` session and focuses Ghostty by default. To
change these settings, copy the example configuration:

```bash
mkdir -p ~/.config/open-in-vim
cp -n config.example.yaml ~/.config/open-in-vim/config.yaml
```

Edit `~/.config/open-in-vim/config.yaml` and change the values you need. The
copy command leaves an existing config file untouched.

| Option | Description | Default |
| --- | --- | --- |
| `session` | The running Herdr session to open files in. | `default` |
| `terminal` | The terminal app to focus, by name or full app path. | `Ghostty` |
| `herdr_path` | Full path to the Herdr executable, if it can't be found automatically. | Herdr on the app's `PATH`, then `~/.local/bin/herdr` |
| `program` | Binary to open the file with, such as `vim` or `nano`. | `nvim` |

To find your Herdr executable's path, run `command -v herdr` in your terminal.
The program must be on the Herdr tab's `PATH` and will receive the file path
as its argument. For `nvim`, `/opt/homebrew/bin/nvim` is also tried as a fallback.

All settings are optional and take effect the next time you open a file.

## Update

Run `./update.sh` again to build and install the latest version. The script
keeps a backup of the previous app in `~/Applications` and prints its location.

For implementation and troubleshooting details, see [AGENTS.md](AGENTS.md).

## License

MIT
