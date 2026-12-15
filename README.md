# Veloix Deobfuscator

A static-analysis tool that turns Lua files protected with the VELOIX obfuscator into readable Luau. It reads the encoded constants, VM handlers, closures and entry points from the protected file itself, then rebuilds structured code.

The project uses only the Python standard library. It never executes protected input.

> [!NOTE]
> The recovered names and formatting are generated. The original source names are destroyed by the obfuscator and cannot be recovered.

## Contents

- [Quick start](#quick-start)
- [Usage](#usage)
- [How it works](#how-it-works)
- [Project layout](#project-layout)
- [Capabilities](#capabilities)
- [Known limitations](#known-limitations)
- [Testing](#testing)
- [License and header](#license-and-header)
- [Safety and authorization](#safety-and-authorization)

## Quick start

Requirements:

- Python 3.10 or newer
- No third-party packages

Run the tool from the project folder:

```bash
python main.py input.lua -o output.lua
```

Try the included sample:

```bash
python main.py examples/sample_input.lua -o output.lua
```

The reference result is available at [`examples/sample_output.lua`](examples/sample_output.lua).

## Usage

```bash
python main.py INPUT.lua [OPTIONS]
```

| Option | Description |
| --- | --- |
| `-o, --output PATH` | Write the result to a file. Use `-` or omit this option to print to standard output. |
| `--main-entry N` | Override the automatically detected main-entry handler index. |
| `--quiet` | Hide the completion summary and warnings. |
| `--version` | Show the tool version. |
| `-h, --help` | Show command help. |

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Deobfuscation completed. Warnings may be printed to standard error. |
| `1` | The input could not be recognized, decoded or reconstructed. |
| `2` | The input file could not be read. |

## How it works

VELOIX is a Lua source virtualizer. Protected files contain an encoded constant table, a handler table that implements a register VM, a root wrapper, and closure wrappers for Lua functions. The deobfuscator reverses these layers:

1. **Detect the format** (`veloix/detection.py`): find VELOIX markers and extract the constant-table name, root entry and root global names.
2. **Decode constants** (`veloix/decoders.py`): decode the per-file base85 alphabet, unpack the base91-like payload, parse the length-prefixed container, and decrypt encrypted entries with the file's byte cipher.
3. **Recover the cipher** (`veloix/detection.py`): read startup assignments to VM cells, verify candidate parameters by text quality, and fall back to a permutation search when needed.
4. **Extract the VM** (`veloix/vm_model.py`): find handlers, closure wrappers, upvalue cells and the handlers owned by each function.
5. **Select the main entry**: look for the success path after the bootstrap code. If no success path is found, use the root entry. Use `--main-entry` to override this choice.
6. **Lift handlers** (`veloix/vm_lifting.py`): parse handler bodies, resolve registers, cells, globals and constants, and produce intermediate goto-based blocks.
7. **Analyze and prune** (`veloix/vm_analysis.py`): keep code reachable from the main entry, remove dead register stores with liveness analysis, and clean up the lifted text.
8. **Reconstruct Luau** (`veloix/reconstruction.py`): turn control-flow graphs into `if`/`elseif`/`else`, `while`, numeric `for` and generic `for` blocks, rename live variables and render the result.
9. **Write output** (`veloix/output.py`, `veloix/cli.py`, `veloix/pipeline.py`): save the file, print statistics and report errors without tracebacks.

For details about the file format, see [`docs/FORMAT.md`](docs/FORMAT.md).

## Project layout

```text
veloix_deobfuscator/
├── main.py                     Command-line entry point
├── veloix/
│   ├── errors.py               Error types
│   ├── lua_lexer.py            Lua tokenizer and string scanner
│   ├── lua_parser.py           Lua parser and handler wrapper matcher
│   ├── lua_ast.py              AST tools, simplification and rendering
│   ├── decoders.py             Base85, base91, container, cipher and text decoders
│   ├── detection.py            VELOIX recognition and metadata discovery
│   ├── vm_model.py             Handler and closure extraction, ownership and entry selection
│   ├── vm_lifting.py           VM handler lifter and text cleanup
│   ├── vm_analysis.py          Reachability pruning and dead-store removal
│   ├── reconstruction.py       Control-flow reconstruction and Luau emitter
│   ├── pipeline.py             End-to-end processing
│   ├── output.py               Output writing and summary formatting
│   └── cli.py                  Argument parsing and error handling
├── tests/
│   ├── fixture_builder.py      Synthetic fixture generator and encoders
│   ├── fixtures/               Sample, plain and malformed test inputs
│   ├── test_decoders.py
│   ├── test_syntax.py
│   ├── test_model.py
│   ├── test_cli.py
│   └── test_sample.py
├── examples/
│   ├── sample_input.lua        Research sample
│   └── sample_output.lua       Reference rebuilt output
├── docs/
│   ├── FORMAT.md               Reverse-engineered format notes
│   └── LIMITATIONS.md          Limitations and unsupported features
├── LICENSE                     BSD 3-Clause License
└── README.md
```

## Capabilities

### Confirmed on the research sample and synthetic fixtures

- Rejects plain Lua and recognizes VELOIX-protected input.
- Decodes custom base85 alphabets, base91-like payloads, length-prefixed containers and encrypted constant entries.
- Finds cipher parameters from the file and repairs multi-layer text encoding artifacts.
- Extracts handlers, closures, upvalue cells and function ownership dynamically.
- Rebuilds `if`/`elseif`/`else`, `while`, numeric `for`, generic `for` and function declarations.
- Removes dead stores, empty blocks and unreachable handlers.
- Produces valid Luau for the included sample; the reference output compiles with `luau-compile --null`.
- Handles synthetic fixtures with different alphabets, cipher parameters, payload lengths, table sizes, closure layouts and bootstrap layouts without code changes.

### Inferred behavior

- Main-entry selection looks for the success `print` path after the bootstrap code. If the bootstrap layout is different, the tool uses the root entry. Use `--main-entry` when the correct entry is known.
- Cipher parameters are read from startup cell assignments and checked by text quality, with a permutation fallback. A file that builds the cipher another way can fail with a `DecodeError`.
- Wrapper discovery follows the VELOIX template shape seen in protected files. The constant-table name is discovered dynamically, but wrapper variable names are expected to follow that template.

### Known limitations

- Original variable, function and parameter names are not recovered. Output uses generated names such as `vN`, `fnN`, `fns.fnN`, `tN` and loop names.
- The tool only performs static analysis. It does not run the protected file or verify runtime behavior.
- VELOIX variants that change the handler instruction set, wrapper structure, encryption scheme or container format may fail.
- Handlers that use Lua syntax outside the supported parser subset can be skipped with a warning.
- Complex control flow with multiple loop exits or irreducible branches can produce warnings or an approximate structure. Always review the output.
- Code loaded at runtime through `loadstring` or remote URLs is not followed.
- Decoded constants that are not readable text remain raw and are reported in warnings.

More detail is in [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md).

## Testing

Run the test suite from the project folder:

```bash
python -m unittest discover -s tests -v
```

The tests cover decoding, parsing, the VM model, the command line, malformed inputs, synthetic fixtures and the full research sample. The Luau compile check is skipped automatically when `luau-compile` is not installed.

## License and header

Veloix Deobfuscator is released under the [BSD 3-Clause License](LICENSE).

Our header comes with the code because this project uses Proton Services code. Every Python file starts with:

```python
# Proton Services made this. Credit us.
```

You can change or remove that header in any Python file, such as `main.py` or the files in `veloix/`. The project and its derivatives remain under the BSD 3-Clause License, so keep the copyright notice and license terms with redistributed copies.

## Safety and authorization

This tool performs static analysis only. Use it only on files that you own or have permission to inspect. It does not execute protected input or rebuilt output.
