# VELOIX Protected File Format (Reverse-Engineered)

This document describes the VELOIX layers recovered from the research sample and generalized in the implementation. Exact function names and numeric constants vary per file; the structural layers are what the deobfuscator detects.

## 1. Source envelope

A protected file normally starts with a header comment matching:

```lua
-- This file was protected using VELOIX Obfuscator | [...]
```

Inside the source there are:

- two large string literals used to build the constant table;
- a table of handlers keyed by decoded constant values;
- one or more nested closure wrapper functions;
- a root wrapper invocation containing a global name list and root handler entry.

The deobfuscator scans string literals rather than relying on specific decoder function names, so renamed `_aWV`/`_bWA` helpers or different literal order do not matter. The table variable name is discovered by the most frequent `[TABLE[n]] = function(...)` pattern.

## 2. Constant table decoding

Let `_cRA` be the alphabet literal and `_d` the packed payload literal (all decoded from Lua escapes first).

### Layer 1: custom base85 alphabet

The alphabet literal is decoded by grouping characters into 5-character chunks. Each character byte `c` contributes digit `c - 33` in base 85. Each full chunk encodes 4 bytes big-endian. Final partial chunks are padded with digit 84 (`u`) and produce `chunk_length - 1` bytes.

The result is an alphabet of printable bytes (91 bytes in the sample).

### Layer 2: base91-like packed payload

Packed characters are mapped through the decoded alphabet to digits 0..90. Character pairs produce a value `v = d1 + d2 * 91`. Bits of `v` are appended to a little-endian accumulator; the width added is 13 bits when `(v & 8191) > 88`, otherwise 14 bits. Accumulated complete bytes are emitted from the low end. A final unpaired digit, if present, emits one last byte.

### Layer 3: length-prefixed container

The packed payload is a flat sequence of entries:

```
[2-byte big-endian length][length bytes]...
```

Entries can be plain printable ASCII strings, encrypted strings, or other raw values. The number and lengths of entries vary per file.

### Layer 4: incremental cipher for encrypted entries

Entries that are not printable ASCII are decrypted with a three-parameter byte cipher. In the sample the parameters are `a = 197`, `b = 213`, `p0 = 157`, and the formula is:

```
previous = p0
for i = 1..#raw:
    key = (a + i * b + previous) mod 256
    plain[i] = (raw[i] - key) mod 256
    previous = raw[i]
```

The parameters are stored dynamically in a startup handler by assigning numeric temporaries into cell slots such as `U[0x4][1]`, `U[0x5][1]`, `U[0x6][1]`. The implementation extracts those source-ordered assignments, validates decoded text quality, and falls back to permutation search over candidate numbers if needed. Decoded text can contain legacy multi-level encoding artifacts; `fix_text` repairs repeated Latin-1/UTF-8 mojibake layers.

## 3. Handler table and VM functions

Handlers are entries shaped like:

```lua
[CONST[n]] = function(_, U, B, R, P, X)
    ...
    return CONST[target]
end
```

Where:

- `_` is the frame/register table (`_.sN` registers);
- `U` is the closure-cell table, with `U[index][1]` holding captured values;
- `B` is the environment/global table (`B["print"]` resolves to global `print`);
- `R` resolves chunk globals/calls;
- `P`/`X` are VM runtime parameters;
- `CONST[n]` references decoded constant entry `n`.

Handler transitions are encoded as `return CONST[target]`, conditional `if ... then return CONST[a] else return CONST[b] end`, and halt handlers ending in `return false`.

## 4. Closures and upvalues

Functions created by protected code use a repeated closure wrapper template:

```lua
function(...)
    local H,G,S
    H={}
    H.s1={...}
    S={U[0x1],{}}
    G=CONST[entry]
    while G do G=X[G](H,S,B,R,P,X) end
    return R(H.s0)
end
```

The implementation extracts `entry` and the `S={...}` upvalue list. Upvalue entries `U[index]` map to the parent function's cell table by 1-based index; literal `{}` entries create new anonymous cells. The root function's cell names come from the root wrapper's global name list (for example `G={S,K,...}`).

## 5. Function ownership and entry selection

Handlers reachable from the root entry belong to the root function. Handlers reachable from each closure entry belong to that closure function. In valid files these reachable sets are disjoint; unreachable handlers are dead code and are dropped. If overlap is detected, the analyzer preserves the first owner and emits a warning.

The root wrapper contains an anti-tamper/bootstrap path before the user's main code. In the sample, root entry `1407` eventually passes through a validator and a handler that prints `"pass"` before dispatching to handler `2145`. The deobfuscator lifts root-owned handlers and looks for a `print(...)` path followed by a dispatcher target to infer the main entry. If no such path exists it uses the root entry directly; `--main-entry` overrides this.

## 6. Lifting and reconstruction

Handler bodies are parsed to an AST. A symbolic lifter walks each handler and:

- resolves registers, cells, globals and constants;
- folds expressions and constant decodes;
- records assignments, call statements, returns and conditional branches as goto blocks;
- preserves register writes that are observable across handlers.

Liveness analysis removes pure dead register stores. Text cleanup folds constant tables, inlines safe temporary variables, removes redundant `unpack` braces, converts index syntax to dot syntax, and drops empty control flow.

The reconstruction pass builds a CFG from goto targets, computes dominators/backedges to recognize loops and exits, detects numeric and generic `for` loops from loop headers, converts remaining branches into `if`/`elseif`/`else`, and renders clean Luau with generated variable/function names. The original author's names and formatting are unrecoverable because the obfuscator discards them.
