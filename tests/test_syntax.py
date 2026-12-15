# Proton Services made this. Credit us.
import unittest

from veloix.decoders import lua_unescape
from veloix.lua_ast import norm_stmt, simplify, tostr
from veloix.lua_lexer import string_literals, tokenize
from veloix.lua_parser import Parser, configure_kdi_name


class SyntaxTests(unittest.TestCase):
    def test_tokenizer_skips_comments_and_reads_strings(self):
        source = 'local a = "x\\ny" -- comment\nlocal b = [=[long\ntext]=]\nlocal c = 0x10\n'
        tokens = tokenize(source)
        texts = [text for _, text, _ in tokens]
        self.assertIn("local", texts)
        self.assertIn("0x10", texts)
        self.assertNotIn("comment", texts)
        literals = string_literals(source)
        self.assertEqual(literals[0], "x\\ny")
        self.assertIn("long\ntext", literals[1])

    def test_parser_and_normalizer(self):
        configure_kdi_name("_KDI")
        body = 'local x = 1 + 2\nif x > 2 then return _KDI[7] else return false end\n'
        tokens = tokenize(body)
        statements = Parser(tokens, body).parse_program()
        self.assertEqual(statements[0][0], "local")
        self.assertEqual(statements[1][0], "if")
        normalized = [norm_stmt(statement, 1) for statement in statements]
        self.assertEqual(normalized[1][0], "if")
        self.assertEqual(normalized[1][2][0][0], "return_goto")
        self.assertEqual(normalized[1][2][0][1], 7)
        self.assertEqual(normalized[1][3][0][0], "return_halt")

    def test_expression_simplify_and_render(self):
        expression = ("bin", "+", ("num", 1), ("bin", "*", ("num", 2), ("num", 3)))
        self.assertEqual(tostr(simplify(expression)), "1 + 2 * 3")
        self.assertEqual(tostr(("call", ("global", "print"), [("str", b"hi")])), 'print("hi")')


if __name__ == "__main__":
    unittest.main()
