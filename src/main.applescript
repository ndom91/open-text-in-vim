-- OpenInVim: open dropped/associated files in your configured program inside
-- Herdr session, then focus the configured terminal.

on open theFiles
  try
    repeat with theFile in theFiles
      set filePath to POSIX path of theFile
      set fileDir to do shell script "dirname " & quoted form of filePath
      set editorScript to "program=$(command -v \"$2\" || true); " & ¬
        "if [ -z \"$program\" ] && [ \"$2\" = nvim ]; then program=/opt/homebrew/bin/nvim; fi; " & ¬
        "if [ ! -x \"$program\" ] || [ -d \"$program\" ]; then printf 'Program not found: %s. Add it to your shell PATH.\\n' \"$2\" >&2; exec \"${SHELL:-/bin/sh}\" -i; fi; " & ¬
        "exec \"$program\" \"$1\""
      set editorCommand to " exec sh -c " & quoted form of editorScript & " sh " & quoted form of filePath
      set helperPath to (POSIX path of (path to me)) & "Contents/Resources/open-in-herdr"
      do shell script quoted form of helperPath & " " & quoted form of fileDir & " " & quoted form of editorCommand
    end repeat
  on error errorMessage
    display dialog errorMessage with title "OpenInVim" buttons {"OK"} default button "OK" with icon stop
  end try
end open
