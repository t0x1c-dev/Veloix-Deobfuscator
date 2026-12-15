# Proton Services made this. Credit us.
import re

from .vm_lifting import Lifter, apply_cleanup, compute_persistent

_GOTO_RE = re.compile(r"goto H_(\d+)")
_STORE_RE = re.compile(r"^s(\d+) = (.*)$")
_REG_RE = re.compile(r"\bs(\d+)\b")
_CLOSURE_RE = re.compile(r"^fn_\d+$")
_CALL_RE = re.compile(r"(?:[A-Za-z_]\w*|\]|\))\s*\(")


def _is_plain_store(line):
    match = _STORE_RE.match(line)
    if not match:
        return None
    return int(match.group(1)), match.group(2)


def _is_pure(rhs):
    if _CLOSURE_RE.match(rhs):
        return True
    return _CALL_RE.search(rhs) is None


def _succs(lines):
    out = set()
    for line in lines:
        stripped = line.strip()
        if stripped.startswith("goto ") or (stripped.startswith("if ") and "goto" in stripped):
            for target in _GOTO_RE.findall(stripped):
                out.add(int(target))
    return out


def lift_all_handlers(program):
    persistent = compute_persistent(program.parsed)
    lifted = {}
    for index, statements in program.parsed.items():
        owner = program.own.get(index, program.root_entry)
        if statements is None:
            lifted[index] = ["-- [parse error]"]
        else:
            lifted[index] = Lifter(owner, persistent).lift(statements)
    return lifted, persistent


def _blocks_reachable(start, owner, lifted, own, root_entry):
    seen = set()
    order = []
    stack = [start]
    while stack:
        current = stack.pop()
        if (
            current in seen
            or current not in lifted
            or own.get(current, root_entry) != owner
        ):
            continue
        seen.add(current)
        order.append(current)
        successors = []
        for line in lifted[current]:
            successors.extend(int(target) for target in _GOTO_RE.findall(line))
        for target in reversed(successors):
            if target not in seen:
                stack.append(target)
    return order


def build_active_functions(program, lifted, warnings):
    closures_by_home = {}
    for closure in program.closures:
        closures_by_home.setdefault(closure.home, []).append(closure.entry)
    new_funcs = {}
    pending = [(program.root_entry, program.main_entry or program.root_entry)]
    queued = {program.root_entry}
    index = 0
    while index < len(pending):
        function_entry, start = pending[index]
        index += 1
        blocks = _blocks_reachable(
            start, function_entry, lifted, program.own, program.root_entry
        )
        new_funcs[function_entry] = blocks
        for handler in blocks:
            for closure_entry in closures_by_home.get(handler, []):
                if closure_entry not in queued:
                    if closure_entry not in lifted:
                        warnings.append(
                            "closure entry %d referenced from handler %d is missing"
                            % (closure_entry, handler)
                        )
                        continue
                    queued.add(closure_entry)
                    pending.append((closure_entry, closure_entry))
    active = set(handler for blocks in new_funcs.values() for handler in blocks)
    return new_funcs, active


def eliminate_dead_stores(lifted, active):
    active_list = sorted(active)
    successors = {index: _succs(lifted[index]) & active for index in active_list}
    live_in = {}
    changed = True
    while changed:
        changed = False
        for index in active_list:
            lines = lifted[index]
            out = set()
            for target in successors[index]:
                out |= live_in.get(target, set())
            current = set(out)
            for line in reversed(lines):
                stripped = line.strip()
                store = _is_plain_store(stripped)
                if store:
                    number, rhs = store
                    if number not in current and _is_pure(rhs):
                        continue
                    current.discard(number)
                    current.update(int(value) for value in _REG_RE.findall(rhs))
                else:
                    current.update(int(value) for value in _REG_RE.findall(stripped))
            if current != live_in.get(index):
                live_in[index] = current
                changed = True
    removed = 0
    for index in active_list:
        lines = lifted[index]
        out = set()
        for target in successors[index]:
            out |= live_in.get(target, set())
        current = set(out)
        kept = []
        for line in reversed(lines):
            stripped = line.strip()
            store = _is_plain_store(stripped)
            if store:
                number, rhs = store
                if number not in current and _is_pure(rhs):
                    removed += 1
                    continue
                current.discard(number)
                current.update(int(value) for value in _REG_RE.findall(rhs))
            else:
                current.update(int(value) for value in _REG_RE.findall(stripped))
            kept.append(line)
        kept.reverse()
        lifted[index] = kept
    return removed


def clean_active_handlers(lifted, active):
    for index in sorted(active):
        lifted[index] = apply_cleanup(lifted[index])


def prune_unreferenced_functions(new_funcs, lifted, root_entry):
    reference = re.compile(r"\bfn_(\d+)\b")

    def references(blocks):
        found = set()
        for handler in blocks:
            for line in lifted.get(handler, []):
                found.update(int(value) for value in reference.findall(line))
        return found

    final_funcs = {}
    pending = [root_entry]
    seen = set()
    while pending:
        function_entry = pending.pop(0)
        if function_entry in seen or function_entry not in new_funcs:
            continue
        seen.add(function_entry)
        final_funcs[function_entry] = new_funcs[function_entry]
        for target in references(new_funcs[function_entry]):
            if target not in seen:
                pending.append(target)
    return final_funcs
