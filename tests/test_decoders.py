# Proton Services made this. Credit us.
import pathlib
import unittest

from tests.fixture_builder import (
    build_container,
    build_synthetic_source,
    encode_base85,
    encode_base91,
    encrypt_bytes,
    lua_escape,
    make_alphabet,
)
from veloix.decoders import (
    cipher_decode,
    collect_candidate_literals,
    decode_base85,
    decode_base91,
    decode_constants,
    decode_table_literals,
    detect_cipher_params,
    fix_text,
    is_plain_ascii,
    lua_unescape,
    parse_constant_container,
    score_text_bytes,
)
from veloix.detection import collect_cipher_candidates, decode_source, discover_root, discover_table_name, looks_like_veloix
from veloix.errors import DecodeError, FormatError
from veloix.lua_lexer import string_literals


ROOT = pathlib.Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests" / "fixtures"


class DecoderTests(unittest.TestCase):
    def test_lua_unescape_and_quote(self):
        self.assertEqual(lua_unescape("a\\n\\065\\x42\\z   c"), b"a\nABc")
        text = lua_escape(b"hello\x00\"\\")
        self.assertIn("\\000", text)
        self.assertIn('\\"', text)

    def test_base85_roundtrip_custom_alphabet(self):
        for seed in (1, 7, 42, 99):
            alphabet = make_alphabet(seed)
            encoded = encode_base85(alphabet)
            self.assertEqual(decode_base85(encoded), alphabet)

    def test_base91_roundtrip_varied_lengths(self):
        import random

        rng = random.Random(123)
        alphabet = make_alphabet(5)
        for size in (0, 1, 2, 3, 5, 8, 13, 40, 127, 300):
            data = bytes(rng.randrange(256) for _ in range(size))
            encoded = encode_base91(data, alphabet)
            self.assertEqual(decode_base91(encoded, alphabet), data)

    def test_container_parse_and_validation(self):
        entries = [b"alpha", b"", b"gamma"]
        packed = build_container(entries)
        parsed, original = parse_constant_container(packed)
        self.assertEqual(parsed, entries)
        self.assertEqual(original, packed)
        with self.assertRaises(ValueError):
            parse_constant_container(b"\x00\x05abc")

    def test_cipher_roundtrip_and_detection(self):
        params = (33, 17, 211)
        texts = ["hello world", "Players", "ma\u00f1ana", "~tilde start", "!bang start"] + [
            "entry_%02d_value_ABCDEFGHIJKLMNOPQRSTUVWXYZ" % index for index in range(24)
        ]
        raws = [encrypt_bytes(text.encode("utf-8"), *params) for text in texts]
        entries = [b"plain"] + raws
        self.assertEqual(cipher_decode(raws[0], *params), texts[0].encode("utf-8"))
        candidates = [3, 17, 33, 211, 250]
        detected = detect_cipher_params(entries, candidates)
        self.assertEqual(detected, params)
        constants = decode_constants(entries, params)
        self.assertEqual(constants[1].value, texts[0].encode("utf-8"))
        self.assertTrue(constants[1].encrypted)
        self.assertEqual(constants[0].value, b"plain")
        self.assertFalse(constants[0].encrypted)

    def test_cipher_detection_rejects_wrong_candidates(self):
        raw = encrypt_bytes(b"some text value", 12, 34, 56)
        self.assertIsNone(detect_cipher_params([raw], [1, 2, 3]))

    def test_text_score_and_repair(self):
        self.assertGreater(score_text_bytes(b"plain text"), 0.9)
        self.assertEqual(score_text_bytes(b"\x00\x01"), -1.0)
        self.assertEqual(fix_text(b"hello"), b"hello")
        self.assertEqual(is_plain_ascii(b""), True)

    def test_fixture_literals_and_root_discovery(self):
        source = (FIXTURES / "synthetic_veloix.lua").read_text(encoding="utf-8")
        self.assertTrue(looks_like_veloix(source))
        self.assertEqual(discover_table_name(source), "_KDI")
        root, names = discover_root(source, "_KDI")
        self.assertEqual(root, 1)
        self.assertEqual(names, ["S", "K"])
        candidates = collect_cipher_candidates(source)
        self.assertEqual(candidates, [41, 73, 109])
        literals = collect_candidate_literals(string_literals(source))
        raw_entries, alphabet, packed = decode_table_literals(literals)
        self.assertEqual(len(raw_entries), 10)
        self.assertEqual(len(alphabet), 91)
        self.assertGreater(len(packed), 0)

    def test_decode_source_uses_dynamic_parameters(self):
        source = build_synthetic_source(seed=42, cipher=(99, 7, 201), extra_entries=11)
        decoded = decode_source(source)
        self.assertEqual(decoded.cipher_params, (99, 7, 201))
        self.assertEqual(len(decoded.raw_entries), 17)
        self.assertEqual(decoded.constants[2].value, b"synthetic hello")
        self.assertEqual(decoded.constants[4].value, b"closure hello")
        self.assertEqual(decoded.constants[6].value, b"extra_42_0")
        self.assertEqual(decoded.constants[9].value, b"extra_42_3")

    def test_malformed_inputs_raise_clear_errors(self):
        plain = (FIXTURES / "plain_lua.lua").read_text(encoding="utf-8")
        with self.assertRaises(FormatError):
            decode_source(plain)
        malformed = (FIXTURES / "malformed_veloix.lua").read_text(encoding="utf-8")
        with self.assertRaises(DecodeError):
            decode_source(malformed)


if __name__ == "__main__":
    unittest.main()
