# Proton Services made this. Credit us.
from pathlib import Path

from .errors import VeloixError


def write_output(path: str, text: str) -> None:
    destination = Path(path)
    if destination.parent and str(destination.parent) not in ("", "."):
        destination.parent.mkdir(parents=True, exist_ok=True)
    try:
        destination.write_text(text, encoding="utf-8", newline="\n")
    except OSError as exc:
        raise VeloixError("cannot write output file %s: %s" % (path, exc)) from exc


def format_summary(result) -> str:
    stats = result.stats
    lines = [
        "VELOIX deobfuscation complete",
        "  constant entries: %d" % stats.get("entries", 0),
        "  handlers: %d parsed, %d active" % (stats.get("handlers", 0), stats.get("active_handlers", 0)),
        "  closures: %d" % stats.get("closures", 0),
        "  structured functions: %d" % stats.get("functions", 0),
        "  root entry: %s, main entry: %s" % (stats.get("root_entry"), stats.get("main_entry")),
        "  output: %d lines, %d characters" % (stats.get("lines", 0), stats.get("chars", 0)),
        "  warnings: %d" % len(result.warnings),
    ]
    return "\n".join(lines)
