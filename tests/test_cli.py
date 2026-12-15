# Proton Services made this. Credit us.
import pathlib
import subprocess
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests" / "fixtures"


class CliTests(unittest.TestCase):
    def run_cli(self, *arguments):
        return subprocess.run(
            [sys.executable, str(ROOT / "main.py"), *arguments],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )

    def test_help_and_version(self):
        version = self.run_cli("--version")
        self.assertEqual(version.returncode, 0)
        self.assertIn("veloix-deobfuscate", version.stdout)
        help_result = self.run_cli("--help")
        self.assertEqual(help_result.returncode, 0)
        self.assertIn("--main-entry", help_result.stdout)

    def test_output_file_and_summary(self):
        with tempfile.TemporaryDirectory() as directory:
            output = pathlib.Path(directory) / "out.lua"
            result = self.run_cli(
                str(FIXTURES / "synthetic_gate.lua"),
                "-o",
                str(output),
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue(output.exists())
            text = output.read_text(encoding="utf-8")
            self.assertIn('print("synthetic hello")', text)
            self.assertIn("VELOIX deobfuscation complete", result.stderr)
            self.assertIn("main entry: 2", result.stderr)

    def test_quiet_and_stdout(self):
        result = self.run_cli(
            str(FIXTURES / "synthetic_veloix.lua"),
            "--quiet",
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, "")
        self.assertIn('print("synthetic hello")', result.stdout)

    def test_errors_are_reported_without_traceback(self):
        bad = self.run_cli(str(FIXTURES / "plain_lua.lua"))
        self.assertEqual(bad.returncode, 1)
        self.assertIn("error:", bad.stderr)
        self.assertNotIn("Traceback", bad.stderr)
        malformed = self.run_cli(str(FIXTURES / "malformed_veloix.lua"))
        self.assertEqual(malformed.returncode, 1)
        self.assertIn("failed to decode", malformed.stderr)
        missing = self.run_cli(str(FIXTURES / "does_not_exist.lua"))
        self.assertEqual(missing.returncode, 2)
        self.assertIn("cannot read input file", missing.stderr)


if __name__ == "__main__":
    unittest.main()
