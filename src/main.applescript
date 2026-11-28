-- OpenInVim: open dropped/associated files in Neovim inside your existing
-- Herdr session, then focus Ghostty.

on open theFiles
	repeat with theFile in theFiles
		set filePath to POSIX path of theFile
		set fileDir to do shell script "dirname " & quoted form of filePath
		set editorCommand to " exec \"$(command -v nvim || printf '%s' /opt/homebrew/bin/nvim)\" " & quoted form of filePath
		do shell script "set -e; herdr=$(command -v herdr || printf '%s' \"$HOME/.local/bin/herdr\"); " & ¬
			"session=default; config=\"$HOME/.config/open-in-vim/session\"; " & ¬
			"if [ -f \"$config\" ]; then session=$(cat \"$config\"); test -n \"$session\"; fi; " & ¬
			"tab=$(\"$herdr\" --session \"$session\" tab create --cwd " & quoted form of fileDir & " --focus); " & ¬
			"pane=$(printf '%s' \"$tab\" | /usr/bin/plutil -extract result.root_pane.pane_id raw -o - -); " & ¬
			"test -n \"$pane\"; " & ¬
			"\"$herdr\" --session \"$session\" pane run \"$pane\" " & quoted form of editorCommand
		do shell script "open -a Ghostty"
	end repeat
end open
