-- OpenInVim: open dropped/associated files in Neovim inside your existing
-- Herdr session, then focus Ghostty.
--
-- Assumes Apple-silicon Homebrew paths (/opt/homebrew/bin). Edit the paths
-- below if nvim or Herdr live elsewhere.

on open theFiles
	repeat with theFile in theFiles
		set filePath to POSIX path of theFile
		set fileDir to do shell script "dirname " & quoted form of filePath
		set editorCommand to " exec /opt/homebrew/bin/nvim " & quoted form of filePath
		do shell script "set -e; herdr=\"$HOME/.local/bin/herdr\"; " & ¬
			"session=default; config=\"$HOME/.config/open-in-vim/session\"; " & ¬
			"if [ -f \"$config\" ]; then session=$(cat \"$config\"); test -n \"$session\"; fi; " & ¬
			"tab=$(\"$herdr\" --session \"$session\" tab create --cwd " & quoted form of fileDir & " --focus); " & ¬
			"pane=$(printf '%s' \"$tab\" | /usr/bin/plutil -extract result.root_pane.pane_id raw -o - -); " & ¬
			"test -n \"$pane\"; " & ¬
			"\"$herdr\" --session \"$session\" pane run \"$pane\" " & quoted form of editorCommand
		do shell script "open -a Ghostty"
	end repeat
end open
