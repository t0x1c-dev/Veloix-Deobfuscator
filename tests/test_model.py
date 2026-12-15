# Proton Services made this. Credit us.
import pathlib
import unittest

from tests.fixture_builder import build_synthetic_source
from veloix.errors import FormatError, UnsupportedFeature
from veloix.pipeline import deobfuscate_source
from veloix.vm_model import analyze_program


ROOT = pathlib.Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests" / "fixtures"


class ModelAndPipelineTests(unittest.TestCase):
    def test_synthetic_fixture_structure(self):
        source = (FIXTURES / "synthetic_veloix.lua").read_text(encoding="utf-8")
        program = analyze_program(source)
        self.assertEqual(program.root_entry, 1)
        self.assertEqual(program.main_entry, 1)
        self.assertEqual(program.table_name, "_KDI")
        self.assertEqual(len(program.handlers), 4)
        self.assertEqual(len(program.closures), 1)
        self.assertEqual(program.closures[0].home, 1)
        self.assertEqual(program.closures[0].entry, 4)
        self.assertEqual(program.fn_cells[program.root_entry], ["cell_S", "cell_K"])
        self.assertEqual(len(program.fn_cells[4]), 2)
        self.assertEqual(program.fn_cells[4][0], "cell_S")
        self.assertEqual(program.own[1], 1)
        self.assertEqual(program.own[4], 4)
        self.assertNotIn(6, program.own)

    def test_gate_fixture_detects_main_entry_from_success_path(self):
        source = (FIXTURES / "synthetic_gate.lua").read_text(encoding="utf-8")
        program = analyze_program(source)
        self.assertEqual(program.root_entry, 1)
        self.assertEqual(program.main_entry, 2)
        result = deobfuscate_source(source)
        self.assertIn('print("synthetic hello")', result.text)
        self.assertIn('print("closure hello")', result.text)
        self.assertNotIn('print("pass")', result.text)
        self.assertNotIn("fail", result.text)
        self.assertEqual(result.stats["main_entry"], 2)
        self.assertEqual(result.stats["functions"], 1)
        self.assertNotIn("_KDI", result.text)
        self.assertNotIn("cell_", result.text)
        self.assertNotIn("goto ", result.text)

    def test_varied_payloads_alphabets_and_ciphers(self):
        variants = [
            (3, (5, 11, 23), 0),
            (19, (250, 3, 77), 5),
            (77, (17, 200, 41), 13),
        ]
        for seed, cipher, extra in variants:
            source = build_synthetic_source(seed=seed, cipher=cipher, extra_entries=extra)
            program = analyze_program(source)
            self.assertEqual(program.decoded.cipher_params, cipher)
            self.assertEqual(len(program.decoded.raw_entries), 6 + extra)
            result = deobfuscate_source(source)
            self.assertEqual(result.stats["cipher_params"], cipher)
            self.assertEqual(result.stats["entries"], 6 + extra)
            self.assertIn('print("synthetic hello")', result.text)
            self.assertIn('print("closure hello")', result.text)
            self.assertNotIn("unused handler", result.text)

    def test_main_entry_override(self):
        source = (FIXTURES / "synthetic_gate.lua").read_text(encoding="utf-8")
        result = deobfuscate_source(source, main_entry=1)
        self.assertEqual(result.stats["main_entry"], 1)
        self.assertIn('print("pass")', result.text)
        self.assertIn('print("fail")', result.text)
        self.assertIn('print("synthetic hello")', result.text)

    def test_invalid_and_unsupported_inputs(self):
        with self.assertRaises(FormatError):
            deobfuscate_source("local x = 1\n")
        source = (FIXTURES / "synthetic_gate.lua").read_text(encoding="utf-8")
        with self.assertRaises(UnsupportedFeature):
            deobfuscate_source(source, main_entry=999)
        with self.assertRaises(UnsupportedFeature):
            deobfuscate_source(source, main_entry=4)


if __name__ == "__main__":
    unittest.main()
