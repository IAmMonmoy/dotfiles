"""Exercise installation and shell setup without touching the host system."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash")

MOCK = r"""
import json
import os
from pathlib import Path
import sys

command = Path(sys.argv[0]).name
args = sys.argv[1:]
with open(os.environ["TEST_EVENTS"], "a") as events:
    events.write(json.dumps([command, args, os.getcwd()]) + "\n")
if command == "uname":
    print(os.environ.get("TEST_SYSTEM", "Darwin") if args == ["-s"]
          else os.environ.get("TEST_ARCH", "arm64"))
elif command == "id":
    print(os.environ.get("TEST_UID", "501") if args == ["-u"] else "testuser")
elif command == "nix":
    if "eval" in args:
        print(os.environ.get("TEST_CONFIG_USER", "testuser"))
    elif "build" in args:
        if os.environ.get("TEST_BUILD_FAIL"):
            sys.exit(1)
        print(os.environ["TEST_ACTIVATION"])
    else:
        sys.exit("Unexpected nix invocation")
elif command == "grep":
    sys.exit(int(os.environ.get("TEST_GREP_STATUS", "1")))
elif command == "dscl":
    print("UserShell: " + os.environ.get("TEST_LOGIN_SHELL", "/bin/zsh"))
elif command == "sudo":
    assert args == ["tee", "-a", "/etc/shells"]
    assert sys.stdin.read().strip() == os.environ["HOME"] + "/.nix-profile/bin/fish"
elif command == "chsh":
    assert args == ["-s", os.environ["HOME"] + "/.nix-profile/bin/fish"]
elif command != "activate":
    sys.exit("Unexpected mock command: " + command)
"""


class ScriptTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="nixos-mac-test-")
        self.addCleanup(self.temporary.cleanup)
        self.directory = Path(self.temporary.name)
        self.bin = self.directory / "bin"
        self.bin.mkdir()
        self.events = self.directory / "events.jsonl"
        self.home = self.directory / "home"
        self.fish = self.home / ".nix-profile/bin/fish"
        self.fish.parent.mkdir(parents=True)
        self.fish.touch(mode=0o755)
        self.activation = self.directory / "generation"
        self.activation.mkdir()
        for command in ("uname", "id", "nix", "grep", "dscl", "sudo", "chsh"):
            self.mock(self.bin / command)
        self.mock(self.activation / "activate")
        self.env = {
            **os.environ,
            "HOME": str(self.home),
            "PATH": str(self.bin) + os.pathsep + os.environ["PATH"],
            "TEST_EVENTS": str(self.events),
            "TEST_ACTIVATION": str(self.activation),
        }

    def mock(self, path):
        path.write_text(f"#!{sys.executable}\n" + MOCK)
        path.chmod(0o755)

    def run_script(self, name="install.sh", **overrides):
        return subprocess.run(
            [BASH, str(ROOT / name)],
            cwd=self.directory,
            env={**self.env, **overrides},
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            check=False,
        )

    def calls(self, command):
        records = (
            [json.loads(line) for line in self.events.read_text().splitlines()]
            if self.events.exists()
            else []
        )
        return [record for record in records if record[0] == command]

    def test_install_builds_named_activation_from_script_directory(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stdout)
        evaluation = [call for call in self.calls("nix") if "eval" in call[1]]
        self.assertEqual(len(evaluation), 1)
        self.assertIn(".#homeConfigurations", evaluation[0][1])
        self.assertIn("--locked", evaluation[0][1])
        self.assertNotIn("--no-write-lock-file", evaluation[0][1])
        build = [call for call in self.calls("nix") if "build" in call[1]]
        self.assertEqual(len(build), 1)
        self.assertIn(".#homeConfigurations.testuser.activationPackage", build[0][1])
        self.assertIn("--locked", build[0][1])
        self.assertNotIn("--no-write-lock-file", build[0][1])
        self.assertIn("--no-link", build[0][1])
        self.assertEqual(build[0][2], str(ROOT))
        self.assertEqual(len(self.calls("activate")), 1)
        self.assertFalse(self.calls("sudo"))
        self.assertFalse(self.calls("chsh"))

    def test_install_rejects_intel_and_rosetta(self):
        result = self.run_script(TEST_ARCH="x86_64")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls("nix"))

    def test_install_rejects_linux(self):
        result = self.run_script(TEST_SYSTEM="Linux")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls("nix"))

    def test_install_rejects_root(self):
        result = self.run_script(TEST_UID="0")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls("nix"))

    def test_username_mismatch_never_builds_or_activates(self):
        result = self.run_script(TEST_CONFIG_USER="anotheruser")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse([call for call in self.calls("nix") if "build" in call[1]])
        self.assertFalse(self.calls("activate"))

    def test_failed_build_never_activates(self):
        result = self.run_script(TEST_BUILD_FAIL="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls("activate"))

    def test_shell_setup_uses_stable_profile_path(self):
        result = self.run_script("setup-shell.sh")
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertEqual(len(self.calls("sudo")), 1)
        self.assertEqual(self.calls("chsh")[0][1], ["-s", str(self.fish)])

    def test_shell_setup_is_idempotent(self):
        result = self.run_script(
            "setup-shell.sh",
            TEST_GREP_STATUS="0",
            TEST_LOGIN_SHELL=str(self.fish),
        )
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertFalse(self.calls("sudo"))
        self.assertFalse(self.calls("chsh"))

    def test_shell_setup_requires_activated_fish(self):
        self.fish.unlink()
        result = self.run_script("setup-shell.sh")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls("sudo"))
        self.assertFalse(self.calls("chsh"))


if __name__ == "__main__":
    unittest.main()
