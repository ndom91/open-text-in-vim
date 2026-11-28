import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parent.parent


def executable(path, content):
  path.write_text(content)
  path.chmod(0o755)


class ScriptTests(unittest.TestCase):
  def setUp(self):
    self.temp = tempfile.TemporaryDirectory()
    self.addCleanup(self.temp.cleanup)
    self.root = Path(self.temp.name)
    self.home = self.root / "home"
    self.home.mkdir()
    self.bin = self.root / "bin"
    self.bin.mkdir()
    self.log = self.root / "calls"
    self.env = {
      **os.environ,
      "HOME": str(self.home),
      "PATH": f"{self.bin}:/usr/bin:/bin",
      "TEST_LOG": str(self.log),
    }
    executable(
      self.bin / "herdr",
      """#!/bin/sh
printf 'herdr\\n' >> "$TEST_LOG"
printf '<%s>\\n' "$@" >> "$TEST_LOG"
if [ "$3" = tab ]; then
    [ "${FAIL_TAB:-}" != 1 ] || { echo 'session unavailable' >&2; exit 1; }
    [ "${BAD_JSON:-}" != 1 ] || { echo 'invalid json'; exit 0; }
    printf '%s\\n' '{"result":{"root_pane":{"pane_id":"w1:p1"}}}'
fi
if [ "$3" = pane ] && [ "${FAIL_PANE:-}" = 1 ]; then
    echo 'pane unavailable' >&2
    exit 1
fi
""",
    )
    executable(
      self.bin / "open",
      """#!/bin/sh
printf 'open\\n' >> "$TEST_LOG"
printf '<%s>\\n' "$@" >> "$TEST_LOG"
[ "${FAIL_OPEN:-}" != 1 ]
""",
    )

  def run_helper(self, env=None):
    return subprocess.run(
      ["/bin/sh", str(ROOT / "src/open-in-herdr"), "/a dir/it's", " exec editor 'file name'"],
      env=self.env if env is None else env,
      text=True,
      capture_output=True,
    )

  def test_helper_defaults_and_preserves_arguments(self):
    result = self.run_helper()
    self.assertEqual(result.returncode, 0, result.stderr)
    calls = self.log.read_text()
    self.assertIn("<--session>\n<default>\n<tab>\n<create>\n<--cwd>\n</a dir/it's>", calls)
    self.assertIn("<pane>\n<run>\n<w1:p1>\n< exec editor 'file name' 'nvim'>", calls)
    self.assertIn("open\n<-a>\n<Ghostty>", calls)

  def test_helper_uses_configuration(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    custom = self.root / "herdr with spaces"
    shutil.copy(self.bin / "herdr", custom)
    (config / "herdr-path").write_text(str(custom))
    (config / "session").write_text("My session\n")
    (config / "terminal").write_text("My Terminal\n")
    result = self.run_helper()
    self.assertEqual(result.returncode, 0, result.stderr)
    calls = self.log.read_text()
    self.assertEqual(calls.count("<My session>"), 2)
    self.assertIn("open\n<-a>\n<My Terminal>", calls)

  def test_helper_reports_missing_herdr_and_empty_config(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    (config / "herdr-path").write_text("/missing/herdr\n")
    result = self.run_helper()
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("Herdr executable not found", result.stderr)
    (config / "herdr-path").write_text("")
    result = self.run_helper()
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("Herdr path is empty", result.stderr)

  def test_yaml_overrides_legacy_files_and_handles_quoted_values(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    custom = self.root / "herdr with spaces"
    shutil.copy(self.bin / "herdr", custom)
    (config / "session").write_text("Old session\n")
    (config / "terminal").write_text("Old terminal\n")
    (config / "config.yaml").write_text(
      f"session: 'My # session'\nterminal: \"My Terminal\"\nherdr_path: '{custom}'\n"
    )
    result = self.run_helper()
    self.assertEqual(result.returncode, 0, result.stderr)
    calls = self.log.read_text()
    self.assertEqual(calls.count("<My # session>"), 2)
    self.assertIn("open\n<-a>\n<My Terminal>", calls)

  def test_yaml_uses_legacy_values_for_missing_keys(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    (config / "session").write_text("Plain\n")
    (config / "config.yaml").write_text("terminal: Terminal\n")
    result = self.run_helper()
    self.assertEqual(result.returncode, 0, result.stderr)
    self.assertIn("<--session>\n<Plain>", self.log.read_text())
    self.assertIn("open\n<-a>\n<Terminal>", self.log.read_text())

  def test_yaml_rejects_invalid_values(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    for content in ("session: [", "session: 42", "terminal: ''", "sessoin: Plain", "- item", "program: /bin/vim"):
      with self.subTest(content=content):
        (config / "config.yaml").write_text(content)
        result = self.run_helper()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Invalid configuration", result.stderr)
        self.assertFalse(self.log.exists())

  def test_custom_program_is_passed_as_one_shell_argument(self):
    config = self.home / ".config/open-in-vim"
    config.mkdir(parents=True)
    (config / "config.yaml").write_text('program: "vim\\u0027; echo unsafe"\n')
    executable(self.bin / "editor", '#!/bin/sh\nprintf "arg:<%s>\\n" "$@" >> "$TEST_LOG"\n')
    result = self.run_helper()
    self.assertEqual(result.returncode, 0, result.stderr)
    calls = self.log.read_text().splitlines()
    command = next(line[1:-1] for line in calls if line.startswith("< exec editor "))
    subprocess.run(["/bin/sh", "-c", command], env=self.env, check=True)
    self.assertIn("arg:<file name>\narg:<vim'; echo unsafe>", self.log.read_text())

  def test_editor_command_uses_configured_program_and_reports_missing(self):
    source = (ROOT / "src/main.applescript").read_text()
    start = source.index("set editorScript to ")
    end = source.index("\n      set editorCommand", start)
    editor_script = subprocess.check_output(
      ["osascript", "-e", source[start:end] + "\nreturn editorScript"],
      text=True,
    ).rstrip("\n")
    executable(self.bin / "vim", '#!/bin/sh\nprintf "file:<%s>\\n" "$@" >> "$TEST_LOG"\n')
    subprocess.run(
      ["/bin/sh", "-c", editor_script, "sh", "/path/file's name", "vim"],
      env=self.env,
      check=True,
    )
    self.assertIn("file:</path/file's name>", self.log.read_text())
    missing = subprocess.run(
      ["/bin/sh", "-c", editor_script, "sh", "/path/file", "missing-editor"],
      env={**self.env, "SHELL": "/usr/bin/true"},
      text=True,
      capture_output=True,
      check=True,
    )
    self.assertIn("Program not found: missing-editor", missing.stderr)

  def test_helper_reports_herdr_and_terminal_errors(self):
    result = self.run_helper({**self.env, "FAIL_TAB": "1"})
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("session unavailable", result.stderr)
    result = self.run_helper({**self.env, "BAD_JSON": "1"})
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("Could not read the new Herdr pane ID", result.stderr)
    result = self.run_helper({**self.env, "FAIL_PANE": "1"})
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("pane unavailable", result.stderr)
    result = self.run_helper({**self.env, "FAIL_OPEN": "1"})
    self.assertNotEqual(result.returncode, 0)
    self.assertIn("could not focus", result.stderr)

  def test_update_preserves_existing_backups(self):
    project = self.root / "project"
    project.mkdir()
    shutil.copy(ROOT / "update.sh", project / "update.sh")
    executable(project / "build.sh", "#!/bin/sh\nmkdir OpenInVim.app\n")
    installed = self.home / "Applications/OpenInVim.app"
    installed.mkdir(parents=True)
    (installed / "original").write_text("old")
    backup = self.home / "Applications/OpenInVim.app.bak"
    backup.mkdir()
    (backup / "original").write_text("older")
    result = subprocess.run(
      ["/bin/bash", str(project / "update.sh")],
      env=self.env,
      text=True,
      capture_output=True,
    )
    self.assertEqual(result.returncode, 0, result.stderr)
    self.assertTrue(installed.is_dir())
    self.assertEqual((backup / "original").read_text(), "older")
    self.assertEqual((Path(f"{backup}.1") / "original").read_text(), "old")

  def test_update_restores_backup_when_install_fails(self):
    project = self.root / "project"
    project.mkdir()
    shutil.copy(ROOT / "update.sh", project / "update.sh")
    executable(project / "build.sh", "#!/bin/sh\nmkdir OpenInVim.app\n")
    installed = self.home / "Applications/OpenInVim.app"
    installed.mkdir(parents=True)
    (installed / "original").write_text("old")
    executable(
      self.bin / "mv",
      """#!/bin/sh
if [ "$1" = OpenInVim.app ]; then exit 1; fi
exec /bin/mv "$@"
""",
    )
    result = subprocess.run(
      ["/bin/bash", str(project / "update.sh")],
      env=self.env,
      text=True,
      capture_output=True,
    )
    self.assertNotEqual(result.returncode, 0)
    self.assertEqual((installed / "original").read_text(), "old")
    self.assertIn("Restored the previous app", result.stderr)

  def test_default_handler_does_not_register_html(self):
    script = (ROOT / "set-default-handler.sh").read_text()
    match = re.search(r"EXTS=\((.*?)\)", script, re.DOTALL)
    self.assertIsNotNone(match)
    extensions = match.group(1).split()
    self.assertNotIn("html", extensions)
    self.assertNotIn("htm", extensions)


if __name__ == "__main__":
  unittest.main()
