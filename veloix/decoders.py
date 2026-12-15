# Proton Services made this. Credit us.
from dataclasses import dataclass
from typing import Iterable, Optional, Sequence, Tuple


@dataclass(frozen=True)
class TableCipher:
    table: Tuple[int, ...]
    multiplier: int
    initial: int


@dataclass
class DecodedConstant:
    index: int
    raw: bytes
    value: bytes
    encrypted: bool
    valid_text: bool


def lua_unescape(text: str) -> bytes:
    out = bytearray()
    i = 0
    n = len(text)
    simple = {
        "a": 7,
        "b": 8,
        "f": 12,
        "n": 10,
        "r": 13,
        "t": 9,
        "v": 11,
        "\\": 92,
        '"': 34,
        "'": 39,
        "\n": 10,
    }
    while i < n:
        c = text[i]
        if c != "\\":
            out.extend(c.encode("utf-8"))
            i += 1
            continue
        i += 1
        if i >= n:
            break
        c = text[i]
        if c in simple:
            out.append(simple[c])
            i += 1
        elif c.isdigit():
            j = i
            value = 0
            while j < n and j < i + 3 and text[j].isdigit():
                value = value * 10 + int(text[j])
                j += 1
            out.append(value & 255)
            i = j
        elif c == "x":
            j = i + 1
            value = 0
            while j < n and text[j] in "0123456789abcdefABCDEF":
                value = value * 16 + int(text[j], 16)
                j += 1
            out.append(value & 255)
            i = j
        elif c == "z":
            i += 1
            while i < n and text[i] in " \t\r\n":
                i += 1
        else:
            out.extend(c.encode("utf-8"))
            i += 1
    return bytes(out)


def quote_lua_bytes(data: bytes) -> str:
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        text = None
    if text is not None and all(ch.isprintable() or ch in " \n\r\t" for ch in text):
        out = ['"']
        for ch in text:
            if ch == '"':
                out.append('\\"')
            elif ch == "\\":
                out.append("\\\\")
            elif ch == "\n":
                out.append("\\n")
            elif ch == "\r":
                out.append("\\r")
            elif ch == "\t":
                out.append("\\t")
            else:
                out.append(ch)
        out.append('"')
        return "".join(out)
    out = ['"']
    for b in data:
        if b == 34:
            out.append('\\"')
        elif b == 92:
            out.append("\\\\")
        elif 32 <= b < 127:
            out.append(chr(b))
        elif b == 10:
            out.append("\\n")
        elif b == 13:
            out.append("\\r")
        elif b == 9:
            out.append("\\t")
        else:
            out.append("\\%03d" % b)
    out.append('"')
    return "".join(out)


def decode_base85(data: bytes) -> bytes:
    out = bytearray()
    i = 0
    n = len(data)
    while i < n:
        count = min(5, n - i)
        value = 0
        for j in range(count):
            digit = data[i + j] - 33
            if digit < 0 or digit >= 85:
                return b""
            value = value * 85 + digit
        for _ in range(5 - count):
            value = value * 85 + 84
        byte_count = count - 1
        block = [0, 0, 0, 0]
        remaining = value
        for j in range(3, -1, -1):
            block[j] = remaining % 256
            remaining //= 256
        for j in range(byte_count):
            out.append(block[j])
        i += count
    return bytes(out)


def decode_base91(data: bytes, alphabet: bytes) -> bytes:
    if len(alphabet) < 91:
        return b""
    table = {alphabet[i]: i for i in range(91)}
    out = bytearray()
    accumulator = 0
    bit_count = 0
    value = -1
    mask = 0xFFFFFFFF
    for byte in data:
        digit = table.get(byte)
        if digit is None:
            continue
        if value < 0:
            value = digit
        else:
            value += digit * 91
            accumulator = (accumulator | (value << bit_count)) & mask
            if (value & 8191) > 88:
                bit_count += 13
            else:
                bit_count += 14
            value = -1
            while bit_count > 7:
                out.append(accumulator & 255)
                accumulator >>= 8
                bit_count -= 8
    if value >= 0:
        out.append((accumulator | ((value % 91) << bit_count)) & 255)
    return bytes(out)


def parse_constant_container(packed: bytes) -> Tuple[list[bytes], bytes]:
    entries = []
    i = 0
    n = len(packed)
    while i < n:
        if i + 1 >= n:
            raise ValueError("truncated constant length prefix")
        length = packed[i] * 256 + packed[i + 1]
        end = i + 2 + length
        if end > n:
            raise ValueError("constant entry extends past payload")
        entries.append(packed[i + 2:end])
        i = end
    return entries, packed


def is_plain_ascii(raw: bytes) -> bool:
    return all(32 <= b <= 126 for b in raw)


def score_text_bytes(data: bytes) -> float:
    if not data:
        return 0.0
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return -1.0
    total = 0.0
    for ch in text:
        code = ord(ch)
        if 32 <= code <= 126:
            total += 1.0
        elif ch in "\n\r\t":
            total += 0.7
        elif code < 32 or 0x80 <= code <= 0x9F:
            return -1.0
        elif ch.isprintable():
            total += 0.15
        else:
            return -1.0
    return total / len(text)


def cipher_decode(raw: bytes, first: int, step: int, initial: int) -> bytes:
    out = bytearray()
    previous = initial
    for index, value in enumerate(raw, 1):
        key = (first + index * step + previous) & 0xFF
        out.append((value - key) & 0xFF)
        previous = value
    return bytes(out)


def table_cipher_decode(raw: bytes, table: Sequence[int], multiplier: int, initial: int) -> bytes:
    out = bytearray()
    previous = initial
    size = len(table)
    for index, value in enumerate(raw, 1):
        key = (table[(index - 1) % size] + index * multiplier + previous) & 0xFF
        out.append(((value - key) & 0xFF) ^ key)
        previous = value
    return bytes(out)


def decrypt_cipher(raw: bytes, params) -> bytes:
    if isinstance(params, TableCipher):
        return table_cipher_decode(raw, params.table, params.multiplier, params.initial)
    return cipher_decode(raw, *params)


def score_table_cipher(entries: Sequence[bytes], table: Sequence[int], multiplier: int, initial: int) -> float:
    total = 0.0
    count = 0
    for raw in entries:
        if is_plain_ascii(raw):
            continue
        decoded = fix_text(table_cipher_decode(raw, table, multiplier, initial))
        score = score_text_bytes(decoded)
        if score < 0:
            return -1.0
        total += score
        count += 1
    if count == 0:
        return -1.0
    return total / count


def detect_table_cipher(entries: Sequence[bytes], candidates: Sequence[TableCipher]) -> Optional[TableCipher]:
    encrypted = [raw for raw in entries if not is_plain_ascii(raw)]
    if not encrypted or not candidates:
        return None
    best = None
    best_score = -1.0
    for candidate in candidates:
        score = score_table_cipher(encrypted, candidate.table, candidate.multiplier, candidate.initial)
        if score > best_score:
            best_score = score
            best = candidate
    if best is None or best_score < 0.9:
        return None
    return best


def score_cipher_params(entries: Sequence[bytes], first: int, step: int, initial: int) -> float:
    total = 0.0
    count = 0
    for raw in entries:
        if is_plain_ascii(raw):
            continue
        decoded = fix_text(cipher_decode(raw, first, step, initial))
        score = score_text_bytes(decoded)
        if score < 0:
            return -1.0
        total += score
        count += 1
    if count == 0:
        return -1.0
    return total / count


def detect_cipher_params(entries: Sequence[bytes], candidate_numbers: Sequence[int]) -> Optional[Tuple[int, int, int]]:
    numbers = []
    for value in candidate_numbers:
        if value not in numbers and 0 <= value <= 255:
            numbers.append(value)
    if not numbers:
        return None
    encrypted = [raw for raw in entries if not is_plain_ascii(raw)]
    if not encrypted:
        return None
    if len(encrypted) <= 48:
        sample = encrypted
    else:
        step = max(1, len(encrypted) // 48)
        sample = encrypted[::step][:48]
    scored = []
    for first in numbers:
        for step_value in numbers:
            if step_value == first:
                continue
            for initial in numbers:
                if initial == first or initial == step_value:
                    continue
                score = score_cipher_params(sample, first, step_value, initial)
                if score > 0:
                    scored.append((score, (first, step_value, initial)))
    if not scored:
        return None
    scored.sort(key=lambda item: item[0], reverse=True)
    best_params = None
    best_full = -1.0
    for sample_score, params in scored[:8]:
        if sample_score < 0.85:
            break
        full_score = score_cipher_params(encrypted, *params)
        if full_score > best_full:
            best_full = full_score
            best_params = params
    if best_params is None or best_full < 0.9:
        return None
    return best_params


_CP1252 = {
    '\u20ac': 0x80, '\u201a': 0x82, '\u0192': 0x83, '\u201e': 0x84,
    '\u2026': 0x85, '\u2020': 0x86, '\u2021': 0x87, '\u02c6': 0x88,
    '\u2030': 0x89, '\u0160': 0x8a, '\u2039': 0x8b, '\u0152': 0x8c,
    '\u017d': 0x8e, '\u2018': 0x91, '\u2019': 0x92, '\u201c': 0x93,
    '\u201d': 0x94, '\u2022': 0x95, '\u2013': 0x96, '\u2014': 0x97,
    '\u02dc': 0x98, '\u2122': 0x99, '\u0161': 0x9a, '\u203a': 0x9b,
    '\u0153': 0x9c, '\u017e': 0x9e, '\u0178': 0x9f,
}


def _unmoji_bytes(text: str) -> bytes:
    out = bytearray()
    for ch in text:
        code = ord(ch)
        if code < 256:
            out.append(code)
        elif ch in _CP1252:
            out.append(_CP1252[ch])
        else:
            raise ValueError('unmappable character')
    return bytes(out)


def fix_text(data: bytes) -> bytes:
    try:
        text = data.decode('utf-8')
    except UnicodeDecodeError:
        return data
    for _ in range(20):
        try:
            raw = _unmoji_bytes(text)
            repaired = raw.decode('utf-8')
        except Exception:
            break
        if repaired == text:
            break
        text = repaired
    if '\u00c3' in text or '\u00c2' in text:
        for _ in range(8):
            try:
                raw = _unmoji_bytes(text)
            except Exception:
                out = bytearray()
                for ch in text:
                    code = ord(ch)
                    if code < 256:
                        out.append(code)
                    elif ch in _CP1252:
                        out.append(_CP1252[ch])
                    else:
                        out.extend(ch.encode('utf-8'))
                raw = bytes(out)
            repaired = raw.decode('utf-8', errors='replace')
            if repaired == text:
                break
            text = repaired
    return text.rstrip('\x00').encode('utf-8')


def decode_constants(entries: Sequence[bytes], cipher_params) -> list[DecodedConstant]:
    result = []
    for index, raw in enumerate(entries, 1):
        if is_plain_ascii(raw):
            result.append(DecodedConstant(index, raw, raw, False, True))
            continue
        value = raw
        encrypted = False
        if cipher_params is not None:
            decoded = fix_text(decrypt_cipher(raw, cipher_params))
            if score_text_bytes(decoded) >= 0.85:
                value = decoded
                encrypted = True
        result.append(
            DecodedConstant(
                index=index,
                raw=raw,
                value=value,
                encrypted=encrypted,
                valid_text=score_text_bytes(value) >= 0,
            )
        )
    return result


def collect_candidate_literals(string_literals: Iterable[str]) -> list[bytes]:
    out = []
    for literal in string_literals:
        if len(literal) < 8:
            continue
        data = lua_unescape(literal)
        if len(data) >= 8:
            out.append(data)
    return out


def decode_table_literals(literals: Sequence[bytes]) -> Tuple[list[bytes], bytes, bytes]:
    best = None
    for candidate in literals:
        alphabet = decode_base85(candidate)
        if not (32 <= len(alphabet) <= 128):
            continue
        if len(set(alphabet)) < 32:
            continue
        if any(b < 33 or b > 126 for b in alphabet):
            continue
        for packed_literal in literals:
            if packed_literal is candidate or len(packed_literal) < 16:
                continue
            packed = decode_base91(packed_literal, alphabet)
            if len(packed) < 2:
                continue
            try:
                entries, _ = parse_constant_container(packed)
            except ValueError:
                continue
            if not entries:
                continue
            valid = sum(1 for entry in entries if len(entry) <= 4096)
            if valid != len(entries):
                continue
            score = len(entries) + sum(1 for entry in entries if is_plain_ascii(entry))
            if best is None or score > best[0]:
                best = (score, entries, alphabet, packed)
    if best is None:
        raise ValueError("no valid constant table payload decoded")
    return best[1], best[2], best[3]
