# Proton Services made this. Credit us.
import pathlib
import re
import shutil
import subprocess
import unittest

from veloix.pipeline import deobfuscate_source


ROOT = pathlib.Path(__file__).resolve().parents[1]
EXAMPLES = ROOT / "examples"


class SampleTests(unittest.TestCase):
    def test_sample_end_to_end_matches_reference(self):
        source = (EXAMPLES / "sample_input.lua").read_text(encoding="utf-8", errors="surrogateescape")
        expected = (EXAMPLES / "sample_output.lua").read_text(encoding="utf-8")
        result = deobfuscate_source(source)
        self.assertEqual(result.text, expected)
        self.assertEqual(result.stats["root_entry"], 1407)
        self.assertEqual(result.stats["main_entry"], 2145)
        self.assertEqual(result.stats["closures"], 197)
        self.assertEqual(result.stats["entries"], 2626)
        self.assertEqual(result.stats["functions"], 173)
        self.assertEqual(result.stats["cipher_params"], (197, 213, 157))
        self.assertNotRegex(result.text, r"\b_KDI\b")
        self.assertNotRegex(result.text, r"\bcell_[A-Za-z0-9_]+")
        self.assertNotRegex(result.text, r"\bgoto\s+H_\d+")
        self.assertIsNone(re.search(r"^\s*label", result.text, re.MULTILINE))

    def test_l14_sample_strips_tamper_and_decoy_gate(self):
        source = (EXAMPLES / "sample2_input.lua").read_text(encoding="utf-8")
        expected = (EXAMPLES / "sample2_output.lua").read_text(encoding="utf-8")
        result = deobfuscate_source(source)
        self.assertEqual(result.text, expected)
        self.assertEqual(result.stats["root_entry"], 530)
        self.assertEqual(result.stats["main_entry"], 449)
        self.assertEqual(result.stats["closures"], 24)
        self.assertEqual(result.stats["entries"], 532)
        self.assertEqual(result.stats["functions"], 0)
        self.assertIn('print("taken on top")', result.text)
        self.assertNotIn("tamper", result.text)
        self.assertNotIn("detected", result.text)
        self.assertNotIn("newproxy", result.text)
        self.assertNotIn("fns.fn", result.text)
        self.assertEqual(result.text.splitlines()[0], "-- This file was deobfuscated by Proton Services | [v0.1-Beta]")
        self.assertEqual(result.text.count("--"), 1)

    def test_l14_sample_luau_compiles_when_compiler_available(self):
        compiler = pathlib.Path("/tmp/luau/luau-compile")
        if not compiler.exists():
            found = shutil.which("luau-compile")
            if found:
                compiler = pathlib.Path(found)
            else:
                self.skipTest("luau-compile is not installed")
        output = (EXAMPLES / "sample2_output.lua")
        completed = subprocess.run(
            [str(compiler), "--null", str(output)],
            capture_output=True,
            text=True,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr + completed.stdout)

    def test_sample_luau_compiles_when_compiler_available(self):
        compiler = pathlib.Path("/tmp/luau/luau-compile")
        if not compiler.exists():
            found = shutil.which("luau-compile")
            if found:
                compiler = pathlib.Path(found)
            else:
                self.skipTest("luau-compile is not installed")
        output = (EXAMPLES / "sample_output.lua")
        completed = subprocess.run(
            [str(compiler), "--null", str(output)],
            capture_output=True,
            text=True,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr + completed.stdout)


if __name__ == "__main__":
    unittest.main()
