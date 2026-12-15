# Proton Services made this. Credit us.
from dataclasses import dataclass, field

from .reconstruction import emit_program
from .vm_analysis import (
    build_active_functions,
    clean_active_handlers,
    eliminate_dead_stores,
    lift_all_handlers,
    prune_unreferenced_functions,
)
from .vm_model import analyze_program


@dataclass
class DeobfuscationResult:
    text: str
    warnings: list[str] = field(default_factory=list)
    stats: dict = field(default_factory=dict)


def deobfuscate_source(source: str, main_entry=None) -> DeobfuscationResult:
    program = analyze_program(source, main_entry=main_entry)
    lifted, persistent = lift_all_handlers(program)
    new_funcs, active = build_active_functions(program, lifted, program.warnings)
    removed_stores = eliminate_dead_stores(lifted, active)
    clean_active_handlers(lifted, active)
    new_funcs = prune_unreferenced_functions(new_funcs, lifted, program.root_entry)
    active_handlers = set(
        handler for blocks in new_funcs.values() for handler in blocks
    )
    lifted_active = {handler: lifted[handler] for handler in active_handlers}
    closures = [
        (closure.home, closure.entry, closure.upvalues)
        for closure in program.closures
    ]
    info = emit_program(
        lifted_active,
        new_funcs,
        program.own,
        closures,
        program.fn_cells,
        None,
        root_entry=program.root_entry,
        main_entry=program.main_entry,
    )
    warnings = list(program.warnings) + list(info.get("warnings", []))
    stats = {
        "entries": len(program.decoded.raw_entries),
        "handlers": len(program.handlers),
        "closures": len(program.closures),
        "functions": info.get("functions", 0),
        "active_handlers": len(active_handlers),
        "dead_stores_removed": removed_stores,
        "persistent_registers": len(persistent),
        "root_entry": program.root_entry,
        "main_entry": program.main_entry,
        "cipher_params": program.decoded.cipher_params,
        "alphabet_size": len(program.decoded.alphabet),
        "packed_size": len(program.decoded.packed),
        "chars": info.get("chars", len(info.get("text", ""))),
        "lines": info.get("lines", info.get("text", "").count("\n")),
    }
    return DeobfuscationResult(
        text=info["text"],
        warnings=warnings,
        stats=stats,
    )
