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
      set helperPath to (POSIX path of (path to me)) & "Contents/Resources/open-in-herdr"
      do shell script quoted form of helperPath & " " & quoted form of fileDir & " " & quoted form of editorCommand
    end repeat
  on error errorMessage
    display dialog errorMessage with title "OpenInVim" buttons {"OK"} default button "OK" with icon stop
  end try
end open
