# Proton Services made this. Credit us.
from dataclasses import dataclass, field
import re
from typing import Optional

from . import lua_ast
from .decoders import DecodedConstant, decrypt_cipher, fix_text
from .detection import DecodedSource, decode_source, discover_root, discover_table_name, looks_like_veloix
from .errors import FormatError, ParseError, UnsupportedFeature
from .lua_ast import norm_stmt
from .lua_lexer import tokenize
from .lua_parser import Parser, configure_kdi_name, match_end, parse_int, split_ups
from .vm_lifting import Lifter, apply_cleanup, compute_persistent


@dataclass
class HandlerRecord:
    index: int
    raw: str
    body: str
    successors: set[int] = field(default_factory=set)


@dataclass
class ClosureSpec:
    home: int
    entry: int
    upvalues: str


@dataclass
class VeloixProgram:
    source: str
    table_name: str
    decoded: DecodedSource
    handlers: dict[int, HandlerRecord]
    closures: list[ClosureSpec]
    root_entry: int
    root_names: list[str]
    own: dict[int, int]
    parsed: dict[int, Optional[list]]
    fn_cells: dict[int, list[str]]
    warnings: list[str]
    main_entry: Optional[int] = None


def discover_handler_params(source: str, table_name: str) -> tuple[str, ...]:
    tokens = tokenize(source)
    counts = {}
    total = len(tokens)
    for i in range(total - 8):
        if (
            tokens[i][1] == "["
            and tokens[i + 1][1] == table_name
            and tokens[i + 2][1] == "["
            and tokens[i + 3][0] == "num"
            and tokens[i + 4][1] == "]"
            and tokens[i + 5][1] == "]"
            and tokens[i + 6][1] == "="
            and tokens[i + 7][0] == "kw"
            and tokens[i + 7][1] == "function"
            and tokens[i + 8][1] == "("
        ):
            j = i + 9
            params = []
            while j < total and tokens[j][1] != ")":
                if tokens[j][0] == "name":
                    params.append(tokens[j][1])
                j += 1
            key = tuple(params)
            counts[key] = counts.get(key, 0) + 1
    if not counts:
        return ()
    return max(counts.items(), key=lambda item: (item[1], item[0]))[0]


def extract_handlers(source: str, table_name: str) -> dict[int, HandlerRecord]:
    tokens = tokenize(source)
    handlers = {}
    i = 0
    total = len(tokens)
    while i + 7 < total:
        if (
            tokens[i][1] == "["
            and tokens[i + 1][1] == table_name
            and tokens[i + 2][1] == "["
            and tokens[i + 3][0] == "num"
            and tokens[i + 4][1] == "]"
            and tokens[i + 5][1] == "]"
            and tokens[i + 6][1] == "="
            and tokens[i + 7][0] == "kw"
            and tokens[i + 7][1] == "function"
        ):
            try:
                key = parse_int(tokens[i + 3][1])
                end = match_end(tokens, i + 7)
            except (ValueError, IndexError):
                i += 1
                continue
            if end is None:
                i += 1
                continue
            raw_start = tokens[i + 7][2]
            raw_end = tokens[end][2] + 3
            raw = source[raw_start:raw_end]
            param_open = i + 8
            depth = 0
            close_index = None
            j = param_open
            while j < end:
                if tokens[j][1] == "(":
                    depth += 1
                elif tokens[j][1] == ")":
                    depth -= 1
                    if depth == 0:
                        close_index = j
                        break
                j += 1
            if close_index is None:
                i = end + 1
                continue
            body = source[tokens[close_index][2] + 1:tokens[end][2]]
            escaped = re.escape(table_name)
            successors = set(
                int(value)
                for value in re.findall(
                    r"\breturn\s+" + escaped + r"\s*\[\s*(\d+)\s*\]", body
                )
            )
            handlers[key] = HandlerRecord(index=key, raw=raw, body=body, successors=successors)
            i = end + 1
            continue
        i += 1
    return handlers


def _resolve_register_table(raw: str, name: str, limit: Optional[int] = None) -> Optional[str]:
    if limit is None:
        limit = len(raw)
    matches = list(re.finditer(r"\b" + re.escape(name) + r"\s*=\s*", raw[:limit]))
    for match in reversed(matches):
        start = match.end()
        if start >= len(raw) or raw[start] != "{":
            continue
        depth = 0
        for position in range(start, len(raw)):
            if raw[position] == "{":
                depth += 1
            elif raw[position] == "}":
                depth -= 1
                if depth == 0:
                    return raw[start:position + 1]
    return None


def extract_closures(handlers: dict[int, HandlerRecord], table_name: str) -> list[ClosureSpec]:
    configure_kdi_name(table_name)
    from . import lua_parser
    closures = []
    pattern = lua_parser.VMC_RE
    if pattern is None:
        return closures
    for index in sorted(handlers):
        raw = handlers[index].raw
        for match in pattern.finditer(raw):
            entry = int(match.group(5))
            upvalues = match.group(4)
            if not upvalues.startswith("{"):
                resolved = _resolve_register_table(raw, upvalues, match.start())
                if resolved is not None:
                    upvalues = resolved
            closures.append(ClosureSpec(home=index, entry=entry, upvalues=upvalues))
    return closures


def compute_reachable(start: int, handlers: dict[int, HandlerRecord]) -> set[int]:
    seen = set()
    stack = [start]
    while stack:
        current = stack.pop()
        if current in seen or current not in handlers:
            continue
        seen.add(current)
        stack.extend(handlers[current].successors)
    return seen


def compute_owners(
    handlers: dict[int, HandlerRecord],
    root_entry: int,
    closures: list[ClosureSpec],
    warnings: list[str],
) -> dict[int, int]:
    own = {}
    order = [(root_entry, root_entry)]
    seen_entries = {root_entry}
    for closure in closures:
        if closure.entry not in seen_entries:
            seen_entries.add(closure.entry)
            order.append((closure.entry, closure.entry))
    for entry, owner in order:
        if entry not in handlers:
            warnings.append("function entry handler %d is missing" % entry)
            continue
        for handler_index in compute_reachable(entry, handlers):
            existing = own.get(handler_index)
            if existing is None:
                own[handler_index] = owner
            elif existing != owner:
                warnings.append(
                    "handler %d is reachable from owners %d and %d; keeping %d"
                    % (handler_index, existing, owner, existing)
                )
    return own


def build_fn_cells(
    root_entry: int,
    root_names: list[str],
    closures: list[ClosureSpec],
    own: dict[int, int],
    warnings: list[str],
) -> dict[int, list[str]]:
    fn_cells = {root_entry: ["cell_" + name for name in root_names]}
    pending = list(closures)
    for _ in range(32):
        if not pending:
            break
        rest = []
        for closure in pending:
            parent = own.get(closure.home)
            if parent not in fn_cells:
                rest.append(closure)
                continue
            cells = []
            for position, item in enumerate(split_ups(closure.upvalues)):
                match = re.fullmatch(r"[A-Za-z_]\w*\[(.+)\]", item.strip())
                if match:
                    try:
                        parent_index = parse_int(match.group(1))
                    except ValueError:
                        parent_index = -1
                    if 1 <= parent_index <= len(fn_cells[parent]):
                        cells.append(fn_cells[parent][parent_index - 1])
                        continue
                    warnings.append(
                        "closure %d references invalid parent cell %s"
                        % (closure.entry, item)
                    )
                cells.append("cell_f%d_%d" % (closure.entry, position + 1))
            fn_cells[closure.entry] = cells
        pending = rest
    if pending:
        warnings.append(
            "unmapped closures: %s" % [closure.entry for closure in pending[:10]]
        )
    return fn_cells


def build_kdi_text(constants: list[DecodedConstant]) -> dict[int, tuple[str, bytes]]:
    table = {}
    for item in constants:
        kind = "enc" if item.encrypted else "plain"
        table[item.index] = (kind, item.value)
    return table


def parse_handler_records(
    handlers: dict[int, HandlerRecord],
    own: dict[int, int],
    root_entry: int,
) -> tuple[dict[int, Optional[list]], list[tuple[int, str]]]:
    parsed = {}
    errors = []
    for index in sorted(handlers):
        record = handlers[index]
        owner = own.get(index, root_entry)
        try:
            tokens = tokenize(record.body)
            stmts = Parser(tokens, record.body).parse_program()
            parsed[index] = [norm_stmt(stmt, owner) for stmt in stmts]
        except Exception as exc:
            parsed[index] = None
            errors.append((index, str(exc)))
    return parsed, errors


def _collect_expression_bytes(node, out: list[bytes]) -> None:
    if not isinstance(node, tuple):
        return
    if node and node[0] in ("str", "kstr") and isinstance(node[1], bytes):
        out.append(node[1])
        return
    for part in node[1:]:
        if isinstance(part, tuple):
            _collect_expression_bytes(part, out)
        elif isinstance(part, list):
            for item in part:
                if isinstance(item, tuple):
                    _collect_expression_bytes(item, out)


def _iter_statements(statements):
    for statement in statements or []:
        yield statement
        if statement[0] == "do":
            yield from _iter_statements(statement[1])
        elif statement[0] == "if":
            yield from _iter_statements(statement[2])
            yield from _iter_statements(statement[3])
        elif statement[0] in ("while", "forgen", "fornum"):
            body_index = 2 if statement[0] == "while" else 3
            if body_index < len(statement):
                yield from _iter_statements(statement[body_index])


def detect_main_entry(
    parsed,
    own,
    handlers,
    root_entry,
    warnings,
):
    root_handlers = {index for index, owner in own.items() if owner == root_entry}
    persistent = compute_persistent(parsed)
    candidates = []
    success_words = ("pass", "success", "ok", "loaded", "done", "ready", "verified")
    for index in sorted(root_handlers):
        statements = parsed.get(index)
        if not statements:
            continue
        lifted = Lifter(own.get(index, root_entry), persistent).lift(statements)
        cleaned = apply_cleanup(lifted)
        saw_print = False
        printed_text = ""
        for line in cleaned:
            if "print(" in line or re.search(r"\bprint\s*\(", line):
                saw_print = True
                printed_text = line
            if not saw_print:
                continue
            targets = [int(value) for value in re.findall(r"goto H_(\d+)", line)]
            for target in targets:
                if target in root_handlers and target != root_entry:
                    reachable_size = len(compute_reachable(target, handlers))
                    low = (printed_text + " " + line).lower()
                    preference = 1 if any(word in low for word in success_words) else 0
                    candidates.append((preference, reachable_size, index, target))
    if candidates:
        candidates.sort(reverse=True)
        preference, reachable_size, source_handler, target = candidates[0]
        warnings.append(
            "selected main entry %d from success path in handler %d (reachable handlers: %d)"
            % (target, source_handler, reachable_size)
        )
        return target
    warnings.append(
        "no success-print dispatcher found; using root entry %d as main entry" % root_entry
    )
    return root_entry


def analyze_program(source: str, main_entry: Optional[int] = None) -> VeloixProgram:
    decoded = decode_source(source)
    warnings = list(decoded.warnings)
    table_name = decoded.table_name
    if not looks_like_veloix(source):
        raise FormatError("input is not a recognizable VELOIX-protected Lua file")
    root_entry, root_names = discover_root(source, table_name)
    handlers = extract_handlers(source, table_name)
    if not handlers:
        raise FormatError("no VELOIX handler functions found")
    if root_entry not in handlers:
        raise ParseError("VELOIX root handler %d is missing" % root_entry)
    closures = extract_closures(handlers, table_name)
    if not closures:
        warnings.append("no closure wrappers were found; treating input as root-only")
    own = compute_owners(handlers, root_entry, closures, warnings)
    fn_cells = build_fn_cells(root_entry, root_names, closures, own, warnings)
    kdi_text = build_kdi_text(decoded.constants)
    lua_parser_name = table_name
    lua_ast.KDI_NAME = lua_parser_name
    configure_kdi_name(lua_parser_name)
    handler_params = discover_handler_params(source, table_name)
    if len(handler_params) >= 6:
        lua_ast.configure_names(handler_params[0], handler_params[1], handler_params[2], handler_params[3])
    cipher_params = decoded.cipher_params

    def decrypt_literal(data: bytes) -> bytes:
        if cipher_params is None:
            return data
        return fix_text(decrypt_cipher(data, cipher_params))

    lua_ast.configure(
        decoded.raw_entries,
        kdi_text,
        fn_cells,
        decrypt_literal,
    )
    parsed, parse_errors = parse_handler_records(handlers, own, root_entry)
    for index, message in parse_errors[:10]:
        warnings.append("failed to parse handler %d: %s" % (index, message))
    if len(parse_errors) > 10:
        warnings.append("%d additional handler parse errors" % (len(parse_errors) - 10))
    unparsed = [index for index, value in parsed.items() if value is None]
    if root_entry in unparsed:
        raise ParseError("failed to parse VELOIX root handler %d" % root_entry)
    if main_entry is not None:
        if main_entry not in handlers:
            raise UnsupportedFeature("requested main entry %d is not a handler" % main_entry)
        if own.get(main_entry) != root_entry:
            raise UnsupportedFeature(
                "requested main entry %d does not belong to the root function" % main_entry
            )
        selected_main = main_entry
        warnings.append("using user-specified main entry %d" % selected_main)
    else:
        selected_main = detect_main_entry(parsed, own, handlers, root_entry, warnings)
    if parsed.get(selected_main) is None:
        raise ParseError("failed to parse selected main entry handler %d" % selected_main)
    return VeloixProgram(
        source=source,
        table_name=table_name,
        decoded=decoded,
        handlers=handlers,
        closures=closures,
        root_entry=root_entry,
        root_names=root_names,
        own=own,
        parsed=parsed,
        fn_cells=fn_cells,
        warnings=warnings,
        main_entry=selected_main,
    )
