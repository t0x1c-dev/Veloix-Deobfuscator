# Proton Services made this. Credit us.
from dataclasses import dataclass
import re
from typing import Optional

from .decoders import (
    DecodedConstant,
    TableCipher,
    collect_candidate_literals,
    decode_constants,
    decode_table_literals,
    detect_cipher_params,
    detect_table_cipher,
    is_plain_ascii,
)
from .errors import DecodeError, FormatError
from .lua_lexer import string_literals
from .lua_parser import parse_int


@dataclass
class DecodedSource:
    table_name: str
    raw_entries: list[bytes]
    constants: list[DecodedConstant]
    alphabet: bytes
    packed: bytes
    cipher_params: Optional[object]
    warnings: list[str]


def looks_like_veloix(source: str) -> bool:
    if re.search(r"VELOIX", source, re.IGNORECASE):
        return True
    has_handler = re.search(r"\[\s*[A-Za-z_]\w*\s*\[\s*\d+\s*\]\s*\]\s*=\s*function\s*\(", source)
    has_wrapper = re.search(r"while\s+\w+\s+do\s+\w+\s*=\s*X\s*\[\s*\w+\s*\]\s*\(", source)
    return bool(has_handler and has_wrapper)


def discover_table_name(source: str) -> str:
    pattern = re.compile(r"\[\s*([A-Za-z_]\w*)\s*\[\s*\d+\s*\]\s*\]\s*=\s*function\s*\(")
    counts = {}
    for match in pattern.finditer(source):
        name = match.group(1)
        counts[name] = counts.get(name, 0) + 1
    if not counts:
        return "_KDI"
    return max(counts.items(), key=lambda item: (item[1], item[0]))[0]


def discover_root(source: str, table_name: str) -> tuple[int, list[str]]:
    escaped = re.escape(table_name)
    pattern = re.compile(
        r";\s*[A-Za-z_]\w*\s*=\s*\{([A-Za-z0-9_,\s]+)\}\s*;\s*"
        r"[A-Za-z_]\w*\s*=\s*" + escaped + r"\s*\[\s*(\d+)\s*\]"
    )
    match = pattern.search(source)
    if not match:
        pattern = re.compile(
            r"=\s*\{([A-Za-z0-9_,\s]+)\}\s*;\s*[A-Za-z_]\w*\s*=\s*"
            + escaped + r"\s*\[\s*(\d+)\s*\]"
        )
        match = pattern.search(source)
    if not match:
        raise FormatError("could not locate VELOIX root entry or global name list")
    names = [name.strip() for name in match.group(1).split(",") if name.strip()]
    entry = parse_int(match.group(2))
    return entry, names


def collect_cipher_candidates(source: str) -> list[int]:
    value_pattern = r"(0[xX][0-9a-fA-F]+|0[bB][01]+|\d+)"
    candidates = []
    indirect = re.compile(
        r"\b([A-Za-z_]\w*(?:\.\w+)*)\s*=\s*" + value_pattern
        + r"\s*;\s*U\s*\[[^\]]+\]\s*\[[^\]]+\]\s*=\s*\1\b"
    )
    direct = re.compile(r"U\s*\[[^\]]+\]\s*\[[^\]]+\]\s*=\s*" + value_pattern)
    for pattern, group in ((indirect, 2), (direct, 1)):
        for match in pattern.finditer(source):
            try:
                value = parse_int(match.group(group))
            except ValueError:
                continue
            if 0 <= value <= 255 and value not in candidates:
                candidates.append(value)
    return candidates


def collect_cipher_param_groups(source: str) -> list[tuple[int, int, int]]:
    value_pattern = r"(0[xX][0-9a-fA-F]+|0[bB][01]+|\d+)"
    pattern = re.compile(
        r"\b([A-Za-z_]\w*(?:\.\w+)*)\s*=\s*" + value_pattern
        + r"\s*;\s*U\s*\[[^\]]+\]\s*\[[^\]]+\]\s*=\s*\1\b"
    )
    values = []
    for match in pattern.finditer(source):
        try:
            value = parse_int(match.group(2))
        except ValueError:
            continue
        if 0 <= value <= 255:
            values.append(value)
    groups = []
    for index in range(len(values) - 2):
        group = (values[index], values[index + 1], values[index + 2])
        if len(set(group)) == 3 and group not in groups:
            groups.append(group)
    return groups


def _previous_numeric_assignments(text: str) -> dict[str, int]:
    values = {}
    value_pattern = r"(0[xX][0-9a-fA-F]+|0[bB][01]+|\d+)"
    for match in re.finditer(r"\b([A-Za-z_]\w*\.s\d+)\s*=\s*" + value_pattern + r"\s*;", text):
        try:
            values[match.group(1)] = parse_int(match.group(2))
        except ValueError:
            continue
    return values


def collect_table_cipher_candidates(source: str) -> list[TableCipher]:
    tables = []
    literal = re.compile(r"\b([A-Za-z_]\w*\.s\d+)\s*=\s*\{([^{}]*)\}")
    for match in literal.finditer(source):
        items = [item.strip() for item in match.group(2).split(",") if item.strip()]
        if len(items) < 8:
            continue
        values = _previous_numeric_assignments(source[:match.start()])
        numbers = []
        ok = True
        for item in items:
            if not re.fullmatch(r"[A-Za-z_]\w*\.s\d+", item) or item not in values:
                ok = False
                break
            number = values[item]
            if not 0 <= number <= 255:
                ok = False
                break
            numbers.append(number)
        if not ok or len(set(numbers)) < 4:
            continue
        table = tuple(numbers)
        if all(existing.table != table for existing in tables):
            tables.append(table)
    if not tables:
        return []
    value_pattern = r"(0[xX][0-9a-fA-F]+|0[bB][01]+|\d+)"
    multipliers = []
    multiply = re.compile(
        r"\b([A-Za-z_]\w*\.s\d+)\s*=\s*" + value_pattern
        + r"\s*;\s*[A-Za-z_]\w*\.s\d+\s*=\s*[A-Za-z_]\w*\.s\d+\s*\*\s*\1\b"
    )
    for match in multiply.finditer(source):
        try:
            value = parse_int(match.group(2))
        except ValueError:
            continue
        if 1 <= value <= 255 and value not in multipliers:
            multipliers.append(value)
    if not multipliers:
        multipliers = list(range(1, 17))
    indices = []
    lookup = re.compile(
        r"\b([A-Za-z_]\w*\.s\d+)\s*=\s*" + value_pattern
        + r"\s*;\s*[A-Za-z_]\w*\.s\d+\s*=\s*[A-Za-z_]\w*\.s\d+\s*\[\s*\1\s*\]"
    )
    for match in lookup.finditer(source):
        try:
            value = parse_int(match.group(2))
        except ValueError:
            continue
        if value not in indices:
            indices.append(value)
    candidates = []
    for table in tables[:4]:
        initials = []
        for index in indices:
            if 1 <= index <= len(table):
                initial = table[index - 1]
                if initial not in initials:
                    initials.append(initial)
        if table[-1] not in initials:
            initials.append(table[-1])
        for multiplier in multipliers[:4]:
            for initial in initials[:4]:
                candidates.append(TableCipher(table, multiplier, initial))
    return candidates


def decode_source(source: str) -> DecodedSource:
    if not looks_like_veloix(source):
        raise FormatError("input is not a recognizable VELOIX-protected Lua file")
    table_name = discover_table_name(source)
    literals = collect_candidate_literals(string_literals(source))
    if not literals:
        raise DecodeError("no encoded constant table literals found")
    try:
        raw_entries, alphabet, packed = decode_table_literals(literals)
    except ValueError as exc:
        raise DecodeError("failed to decode VELOIX constant table: %s" % exc) from exc
    encrypted = [entry for entry in raw_entries if not is_plain_ascii(entry)]
    warnings = []
    cipher_params = None
    if encrypted:
        from .decoders import score_cipher_params

        best_group = None
        best_group_score = -1.0
        for group in collect_cipher_param_groups(source):
            score = score_cipher_params(encrypted, *group)
            if score > best_group_score:
                best_group_score = score
                best_group = group
        if best_group is not None and best_group_score >= 0.9:
            cipher_params = best_group
        else:
            candidates = collect_cipher_candidates(source)
            cipher_params = detect_cipher_params(raw_entries, candidates)
        if cipher_params is None:
            cipher_params = detect_table_cipher(
                raw_entries, collect_table_cipher_candidates(source)
            )
        if cipher_params is None:
            raise DecodeError(
                "constant table contains encrypted entries but cipher parameters could not be determined"
            )
        if isinstance(cipher_params, TableCipher):
            warnings.append(
                "derived table cipher parameters from source constants: table=%s multiplier=%d initial=%d"
                % (list(cipher_params.table), cipher_params.multiplier, cipher_params.initial)
            )
        else:
            warnings.append(
                "derived constant cipher parameters from source constants: %s" % (cipher_params,)
            )
    constants = decode_constants(raw_entries, cipher_params)
    invalid = [item for item in constants if not item.valid_text]
    if invalid:
        warnings.append("some decoded constants are not valid text: %s" % [item.index for item in invalid[:10]])
    if cipher_params is not None:
        readable = sum(1 for item in constants if item.encrypted)
        if readable == 0:
            warnings.append("cipher parameters were found but no entries decrypted as readable text")
    return DecodedSource(
        table_name=table_name,
        raw_entries=raw_entries,
        constants=constants,
        alphabet=alphabet,
        packed=packed,
        cipher_params=cipher_params,
        warnings=warnings,
    )
