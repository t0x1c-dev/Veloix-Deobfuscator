# Proton Services made this. Credit us.
import re

KEYWORDS = {
    "and",
    "break",
    "continue",
    "do",
    "else",
    "elseif",
    "end",
    "false",
    "for",
    "function",
    "goto",
    "if",
    "in",
    "local",
    "nil",
    "not",
    "or",
    "repeat",
    "return",
    "then",
    "true",
    "until",
    "while",
}

OPERATORS = (
    "...",
    "..=",
    "//=",
    "<<=",
    ">>=",
    "==",
    "~=",
    "<=",
    ">=",
    "..",
    "::",
    "//",
    "<<",
    ">>",
    "+=",
    "-=",
    "*=",
    "/=",
    "%=",
    "^=",
    "->",
)

NUMBER_PATTERN = re.compile(r"0[xX][0-9a-fA-F]+|0[bB][01]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?")


def _read_long_bracket(src: str, start: int) -> tuple[int, str] | None:
    match = re.match(r"\[(=*)\[", src[start:])
    if not match:
        return None
    close = "]" + match.group(1) + "]"
    end = src.find(close, start + len(match.group(0)))
    if end < 0:
        return len(src), src[start:]
    end += len(close)
    return end, src[start:end]


def tokenize(src: str) -> list[tuple[str, str, int]]:
    tokens = []
    i = 0
    n = len(src)
    while i < n:
        c = src[i]
        if c in " \t\r\n":
            i += 1
            continue
        if src.startswith("--", i):
            long_comment = _read_long_bracket(src, i + 2)
            if long_comment is not None:
                i = long_comment[0]
                continue
            end = src.find("\n", i)
            i = n if end < 0 else end + 1
            continue
        if c in ('"', "'"):
            quote = c
            j = i + 1
            while j < n:
                if src[j] == "\\":
                    j += 2
                    continue
                if src[j] == quote:
                    j += 1
                    break
                j += 1
            tokens.append(("str", src[i:j], i))
            i = j
            continue
        if c == "[":
            long_string = _read_long_bracket(src, i)
            if long_string is not None:
                tokens.append(("str", long_string[1], i))
                i = long_string[0]
                continue
        if c.isdigit() or (c == "." and i + 1 < n and src[i + 1].isdigit()):
            match = NUMBER_PATTERN.match(src, i)
            if match:
                tokens.append(("num", match.group(0), i))
                i = match.end()
                continue
        if c.isalpha() or c == "_":
            match = re.match(r"[A-Za-z_][A-Za-z0-9_]*", src[i:])
            word = match.group(0)
            tokens.append(("kw" if word in KEYWORDS else "name", word, i))
            i += len(word)
            continue
        matched = None
        for op in OPERATORS:
            if src.startswith(op, i):
                matched = op
                break
        if matched:
            tokens.append(("op", matched, i))
            i += len(matched)
            continue
        tokens.append(("op", c, i))
        i += 1
    return tokens


def string_literals(src: str) -> list[str]:
    literals = []
    for kind, text, _ in tokenize(src):
        if kind != "str":
            continue
        if text.startswith("["):
            match = re.match(r"\[(=*)\[", text)
            if match:
                close = "]" + match.group(1) + "]"
                if text.endswith(close):
                    literals.append(text[len(match.group(0)):-len(close)])
                else:
                    literals.append(text)
            continue
        if len(text) >= 2:
            literals.append(text[1:-1])
    return literals
