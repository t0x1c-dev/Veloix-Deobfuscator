# Proton Services made this. Credit us.
import argparse
from pathlib import Path
import sys

from . import __version__
from .errors import VeloixError
from .output import format_summary, write_output
from .pipeline import deobfuscate_source


def build_argument_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="veloix-deobfuscate",
        description="Deobfuscate VELOIX-protected Lua files into structured Luau.",
    )
    parser.add_argument("input_file", help="path to the VELOIX-protected Lua file")
    parser.add_argument(
        "-o",
        "--output",
        default="-",
        help="output file path, or - for standard output (default: -)",
    )
    parser.add_argument(
        "--main-entry",
        type=int,
        default=None,
        help="override the detected root main-entry handler index",
    )
    parser.add_argument(
        "--quiet",
        action="store_true",
        help="suppress the summary and warning messages",
    )
    parser.add_argument(
        "--version",
        action="version",
        version="%(prog)s " + __version__,
    )
    return parser


def main(argv=None) -> int:
    parser = build_argument_parser()
    args = parser.parse_args(argv)
    try:
        source_path = Path(args.input_file)
        source = source_path.read_text(encoding="utf-8", errors="surrogateescape")
    except OSError as exc:
        print("error: cannot read input file %s: %s" % (args.input_file, exc), file=sys.stderr)
        return 2
    try:
        result = deobfuscate_source(source, main_entry=args.main_entry)
        if args.output == "-":
            sys.stdout.write(result.text)
        else:
            write_output(args.output, result.text)
    except VeloixError as exc:
        print("error: %s" % exc, file=sys.stderr)
        return 1
    except Exception as exc:
        print("error: unexpected failure: %s" % exc, file=sys.stderr)
        return 1
    if not args.quiet:
        print(format_summary(result), file=sys.stderr)
        for warning in result.warnings:
            print("warning: %s" % warning, file=sys.stderr)
    return 0
