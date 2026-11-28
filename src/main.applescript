-- OpenInVim: open dropped/associated files in Neovim inside your existing
-- Herdr session, then focus the configured terminal.

on open theFiles
	try
		repeat with theFile in theFiles
			set filePath to POSIX path of theFile
			set fileDir to do shell script "dirname " & quoted form of filePath
			set editorScript to "nvim=$(command -v nvim || printf '%s' /opt/homebrew/bin/nvim); " & ¬
				"if [ ! -x \"$nvim\" ]; then printf '%s\\n' 'Neovim not found. Install nvim or add it to your shell PATH.' >&2; exec \"${SHELL:-/bin/sh}\" -i; fi; " & ¬
				"exec \"$nvim\" \"$1\""
			set editorCommand to " exec sh -c " & quoted form of editorScript & " sh " & quoted form of filePath
			do shell script "set -e; config=\"$HOME/.config/open-in-vim\"; " & ¬
				"fail() { printf '%s\\n' \"$1\" >&2; exit 1; }; " & ¬
				"if [ -f \"$config/herdr-path\" ]; then herdr=$(cat \"$config/herdr-path\"); " & ¬
				"[ -n \"$herdr\" ] || fail 'Herdr path config is empty. Set an executable path in ~/.config/open-in-vim/herdr-path.'; " & ¬
				"else herdr=$(command -v herdr || printf '%s' \"$HOME/.local/bin/herdr\"); fi; " & ¬
				"[ -x \"$herdr\" ] && [ ! -d \"$herdr\" ] || fail \"Herdr executable not found: $herdr. Set its full path in ~/.config/open-in-vim/herdr-path.\"; " & ¬
				"session=default; if [ -f \"$config/session\" ]; then session=$(cat \"$config/session\"); " & ¬
				"[ -n \"$session\" ] || fail 'Session config is empty. Set a session name in ~/.config/open-in-vim/session.'; fi; " & ¬
				"terminal=Ghostty; if [ -f \"$config/terminal\" ]; then terminal=$(cat \"$config/terminal\"); " & ¬
				"[ -n \"$terminal\" ] || fail 'Terminal config is empty. Set an app name in ~/.config/open-in-vim/terminal.'; fi; " & ¬
				"if ! tab=$(\"$herdr\" --session \"$session\" tab create --cwd " & quoted form of fileDir & " --focus 2>&1); then " & ¬
				"fail \"Could not create a tab in Herdr session '$session'. Make sure the session is running. $tab\"; fi; " & ¬
				"pane=$(printf '%s' \"$tab\" | /usr/bin/plutil -extract result.root_pane.pane_id raw -o - -) || fail 'Could not read the new Herdr pane ID.'; " & ¬
				"[ -n \"$pane\" ] || fail 'Herdr returned an empty pane ID.'; " & ¬
				"if ! result=$(\"$herdr\" --session \"$session\" pane run \"$pane\" " & quoted form of editorCommand & " 2>&1); then " & ¬
				"fail \"Could not start Neovim in the new Herdr tab. $result\"; fi; " & ¬
				"open -a \"$terminal\" || fail \"Opened the Herdr tab, but could not focus '$terminal'. Check ~/.config/open-in-vim/terminal.\""
		end repeat
	on error errorMessage
		display dialog errorMessage with title "OpenInVim" buttons {"OK"} default button "OK" with icon stop
	end try
end open
