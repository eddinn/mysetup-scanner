"""Tests scripts/keep-history.sh against a made-up scan and a throwaway Git repository.

    python3 -B tests/test_keep_history.py

The scan is a stand-in that prints what each test gives it, so no real computer is read.
"""

import os
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parent.parent / "scripts" / "keep-history.sh"

REPORT = """mysetup-report 1
source=script-sh/0.2.0
tested=yes
os.family=linux
cpu.model=AMD Ryzen 7 7800X3D 8-Core Processor
storage.0.model=Samsung SSD 990 PRO 2TB
mysetup-report-end
"""


class KeepHistory(unittest.TestCase):
    def setUp(self) -> None:
        # Spaces and letters beyond ASCII in every path, as in a member's own folders.
        self.folder = Path(tempfile.mkdtemp(prefix="keep history Åsa-"))
        self.addCleanup(shutil.rmtree, self.folder)
        self.repository = self.folder / "my history"
        self.repository.mkdir()
        # A Git of its own: no global or system settings of whoever runs the tests.
        self.environment = {
            "PATH": os.environ["PATH"],
            "HOME": str(self.folder),
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": str(self.folder / "gitconfig"),
            "LC_ALL": "C",
        }
        self.git("init", "-q")
        self.git("config", "user.name", "Test Member")
        self.git("config", "user.email", "member@example.org")
        self.output = self.folder / "scan-output"
        self.status = self.folder / "scan-status"
        self.arguments = self.folder / "scan-arguments"
        self.scan = self.folder / "mysetup-scan.sh"
        self.scan.write_text(
            "#!/bin/sh\n"
            f'printf "%s\\n" "$*" > "{self.arguments}"\n'
            "echo 'MySetup scan, made up. It sends nothing anywhere.' >&2\n"
            f'cat "{self.output}"\n'
            f'exit "$(cat "{self.status}")"\n'
        )
        self.give(REPORT)

    def git(self, *arguments: str) -> str:
        return subprocess.run(["git", "-C", str(self.repository), *arguments], env=self.environment, check=True,
                              capture_output=True, text=True).stdout

    def give(self, report: str, status: int = 0) -> None:
        self.output.write_text(report)
        self.status.write_text(f"{status}\n")

    def run_tool(self, *arguments: str, scanner: Path | None = None) -> subprocess.CompletedProcess:
        # An answer waits on the tool's input: the scan must never get it (the app would send).
        return subprocess.run(["sh", str(TOOL), "--scanner", str(scanner or self.scan), str(self.repository), *arguments],
                              env=self.environment, input="y\n", capture_output=True, text=True, timeout=60)

    def commits(self) -> list[str]:
        if subprocess.run(["git", "-C", str(self.repository), "rev-parse", "--verify", "--quiet", "HEAD"],
                          env=self.environment, capture_output=True).returncode != 0:
            return []
        return self.git("log", "--format=%s").splitlines()

    def test_the_first_report_is_committed(self) -> None:
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.commits(), ["First MySetup report"])
        self.assertEqual((self.repository / "report.txt").read_text(), REPORT)
        self.assertEqual(self.git("show", "--name-only", "--format=", "HEAD").split(), ["report.txt"])
        self.assertIn('committed "First MySetup report"', result.stdout)
        self.assertNotIn("made up", result.stdout + result.stderr, "the scan's notes are kept for a failure only")
        self.assertEqual(sorted(p.name for p in self.repository.iterdir()), [".git", "report.txt"], "no file is left behind")

    def test_an_unchanged_computer_makes_no_commit_and_no_output(self) -> None:
        self.run_tool()
        report = self.repository / "report.txt"
        os.utime(report, (1_000_000_000, 1_000_000_000))
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((result.stdout, result.stderr), ("", ""))
        self.assertEqual(len(self.commits()), 1)
        self.assertEqual(report.stat().st_mtime, 1_000_000_000, "report.txt is left as it is")

    def test_a_change_is_committed_with_what_changed(self) -> None:
        self.run_tool()
        self.give(REPORT.replace("Samsung SSD 990 PRO 2TB", "WD Black SN850X 4TB"))
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        subject = self.commits()[0]
        self.assertRegex(subject, r"^MySetup report of \d{4}-\d{2}-\d{2}$")
        self.assertEqual(self.git("log", "-1", "--format=%b").strip(), "Changed: storage.0.model")
        self.assertIn("WD Black SN850X 4TB", (self.repository / "report.txt").read_text())

    def test_a_report_cut_short_or_a_failed_scan_changes_nothing(self) -> None:
        self.run_tool()
        for report, status in ((REPORT.replace("mysetup-report-end\n", ""), 0), ("", 0), (REPORT, 4)):
            with self.subTest(status=status, lines=report.count("\n")):
                self.give(report, status)
                result = self.run_tool()
                self.assertEqual(result.returncode, 1)
                self.assertIn("report.txt is unchanged", result.stderr)
                self.assertIn("made up", result.stderr, "the scan's own notes say why")
                self.assertEqual((self.repository / "report.txt").read_text(), REPORT)
                self.assertEqual(len(self.commits()), 1)
                self.assertEqual(self.git("status", "--porcelain"), "")

    def test_only_the_report_is_kept_from_what_the_scan_prints(self) -> None:
        # The PowerShell scan prints its notes around the report when its output is captured; the format lets a reader
        # ignore them.
        self.give("MySetup scan, made up.\r\nCopy everything.\r\n\r\n" + REPORT.replace("\n", "\r\n") + "\r\nA note.\r\n")
        self.assertEqual(self.run_tool().returncode, 0)
        self.assertEqual((self.repository / "report.txt").read_bytes(), REPORT.encode())

    def test_a_git_that_converts_line_endings_changes_nothing(self) -> None:
        # Git for Windows' default; it warned on every change before.
        self.git("config", "core.autocrlf", "true")
        self.git("config", "core.safecrlf", "true")
        self.give(REPORT)
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, "")
        self.assertEqual(self.git("show", "HEAD:report.txt").encode(), REPORT.encode())

    def test_only_report_txt_is_committed(self) -> None:
        self.run_tool()
        (self.repository / "notes.txt").write_text("my own file\n")
        self.git("add", "notes.txt")
        self.give(REPORT.replace("tested=yes", "tested=no"))
        self.assertEqual(self.run_tool().returncode, 0)
        self.assertEqual(self.git("show", "--name-only", "--format=", "HEAD").split(), ["report.txt"])
        self.assertEqual(self.git("diff", "--cached", "--name-only").split(), ["notes.txt"], "the member's own staging stays")

    def test_a_failed_commit_is_made_next_time(self) -> None:
        self.run_tool()
        hook = self.repository / ".git" / "hooks" / "pre-commit"
        hook.write_text("#!/bin/sh\nexit 1\n")
        hook.chmod(0o755)
        changed = REPORT.replace("tested=yes", "tested=no")
        self.give(changed)
        result = self.run_tool()
        self.assertEqual(result.returncode, 1)
        self.assertIn("the next run tries again", result.stderr)
        self.assertEqual(len(self.commits()), 1)
        hook.unlink()
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(self.commits()), 2)
        self.assertEqual(self.git("log", "-1", "--format=%b").strip(), "Changed: tested")

    def test_a_repository_that_is_not_ready_is_refused(self) -> None:
        plain = self.folder / "plain"
        plain.mkdir()
        result = subprocess.run(["sh", str(TOOL), "--scanner", str(self.scan), str(plain)], env=self.environment,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 2)
        self.assertIn("git init", result.stderr)
        missing = self.folder / "missing"
        result = subprocess.run(["sh", str(TOOL), "--scanner", str(self.scan), str(missing)], env=self.environment,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 2)
        self.assertIn("git init", result.stderr)
        for value in (None, ""):
            with self.subTest(email=value):
                if value is None:
                    self.git("config", "--unset", "user.email")
                else:
                    self.git("config", "user.email", value)
                result = self.run_tool()
                self.assertEqual(result.returncode, 2)
                self.assertIn("user.email", result.stderr)
                self.assertEqual(self.commits(), [], "Git never makes up a name from this computer's user and host")

    def test_a_folder_inside_another_repository_is_refused(self) -> None:
        # A home folder kept in Git, say: report.txt must not go into it.
        inner = self.repository / "inner"
        inner.mkdir()
        result = subprocess.run(["sh", str(TOOL), "--scanner", str(self.scan), str(inner)], env=self.environment,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 2)
        self.assertIn("git init", result.stderr)
        self.assertEqual(sorted(p.name for p in self.repository.iterdir()), [".git", "inner"])
        self.assertEqual(list(inner.iterdir()), [])
        self.assertEqual(self.commits(), [])

    def test_one_run_at_a_time(self) -> None:
        lock = self.repository / ".git" / "keep-history.lock"
        lock.mkdir()
        result = self.run_tool()
        self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""), "another run is going")
        self.assertEqual(self.commits(), [])
        self.assertTrue(lock.is_dir(), "the other run's lock is left to it")
        # A lock from a run that was cut off an hour ago is taken over.
        old = time.time() - 2 * 3600
        os.utime(lock, (old, old))
        result = self.run_tool()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.commits(), ["First MySetup report"])
        self.assertFalse(lock.exists())

    def test_a_folder_that_cannot_be_written_changes_nothing(self) -> None:
        if os.geteuid() == 0:
            self.skipTest("root writes anywhere")
        # The folder itself, and Git's folder in it (one made with sudo, say).
        for folder in (self.repository, self.repository / ".git"):
            with self.subTest(folder=folder.name):
                folder.chmod(0o555)
                try:
                    result = self.run_tool()
                finally:
                    folder.chmod(0o755)
                self.assertEqual(result.returncode, 1)
                self.assertIn("Nothing can be written", result.stderr)
                self.assertEqual(self.commits(), [])
                self.assertFalse((self.repository / "report.txt").exists())

    def test_the_app_is_run_in_the_terminal_with_no_input(self) -> None:
        app = self.folder / "mysetup-scan"
        # It fails the run if it gets an answer.
        app.write_text(self.scan.read_text().replace(f'cat "{self.output}"', f'cat "{self.output}"; if read -r line; then exit 9; fi'))
        app.chmod(0o755)
        result = self.run_tool("--", "--extra", scanner=app)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.arguments.read_text().strip(), "--cli --extra")
        self.assertEqual(len(self.commits()), 1)

    def test_wrong_use(self) -> None:
        for arguments in ([], ["a", "b"], ["--nonsense", "a"], ["--scanner"]):
            with self.subTest(arguments=arguments):
                result = subprocess.run(["sh", str(TOOL), *arguments], env=self.environment, capture_output=True, text=True,
                                        timeout=60)
                self.assertEqual(result.returncode, 2)
                self.assertIn("Usage:", result.stderr)


if __name__ == "__main__":
    unittest.main()
