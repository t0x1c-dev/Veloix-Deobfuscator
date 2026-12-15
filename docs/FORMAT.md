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

Entries that are not printable ASCII are decrypted with one of two byte ciphers.

**Three-parameter cipher (research sample).** Parameters are `a = 197`, `b = 213`, `p0 = 157`, and the formula is:

```
previous = p0
for i = 1..#raw:
    key = (a + i * b + previous) mod 256
    plain[i] = (raw[i] - key) mod 256
    previous = raw[i]
```

**Table cipher (second sample, L14 variant).** The file stores a 16-byte key table, a multiplier and an initial value (for example table `[74,112,239,18,182,35,249,116,227,234,142,37,68,120,112,81]`, multiplier `7`, initial `81`). The formula is:

```
previous = initial
for i = 1..#raw:
    key = (table[(i - 1) % 16 + 1] + i * multiplier + previous) mod 256
    plain[i] = ((raw[i] - key) mod 256) XOR key
    previous = raw[i]
```

The three-parameter cipher parameters are stored dynamically in a startup handler by assigning numeric temporaries into cell slots such as `U[0x4][1]`, `U[0x5][1]`, `U[0x6][1]`. For the table cipher, the implementation reads the 16-number table literal, the multiplier from the `i * multiplier` assignment, and the initial value from the table index read in the same handler. It validates decoded text quality and falls back to permutation search over candidate numbers if needed. Decoded text can contain legacy multi-level encoding artifacts; `fix_text` repairs repeated Latin-1/UTF-8 mojibake layers.

## 3. Handler table and VM functions

Handlers are entries shaped like:

```lua
[CONST[n]] = function(_, U, B, R, P, X)
    ...
    return CONST[target]
end
```

The six parameter names are template variables and can change between builds: the research sample uses `(_, U, B, R, P, X)`, while the L14 sample uses `(Z, C, V, H, Y, R)`. The implementation discovers the parameter names from the source and configures the parser/linter accordingly.

Where:

- parameter 1 is the frame/register table (`_.sN` registers);
- parameter 2 is the closure-cell table, with `U[index][1]` holding captured values;
- parameter 3 is the environment/global table (`B["print"]` resolves to global `print`);
- parameters 4-6 are VM runtime/unpack helpers;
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

The local variable names and the loop form vary between builds. The L14 sample uses `local K,L,E;K={};K.s1={...};E={}|PARENT.sN;L=CONST[entry];while L do L=HANDLERS[L](K,E,V,H,Y,R) end;return H(K.s0) end`, and the upvalue expression can be a register holding a table literal (`S={C[0x6],C[0x5],...}`) rather than an inline literal. The implementation resolves that register table and extracts `entry` plus the upvalue list. Upvalue entries that reference the parent cell table map to the parent function's cells by 1-based index; literal `{}` entries create new anonymous cells. The root function's cell names come from the root wrapper's global name list (for example `G={S,K,...}`).

## 5. Function ownership and entry selection

Handlers reachable from the root entry belong to the root function. Handlers reachable from each closure entry belong to that closure function. In valid files these reachable sets are disjoint; unreachable handlers are dead code and are dropped. If overlap is detected, the analyzer preserves the first owner and emits a warning.

The root wrapper contains an anti-tamper/bootstrap path before the user's main code. In the research sample, root entry `1407` eventually passes through a validator and a handler that prints `"pass"` before dispatching to handler `2145`. In the L14 sample, root entry `530` runs a larger anti-tamper gate (decoy `newproxy` loop, service checks, checker closure functions) and handler `308` prints `"pass"` before going to handler `449`, which prints the payload `"taken on top"`.

The deobfuscator lifts root-owned handlers and looks for a `print(...)` path followed by a target handler to infer the main entry. Success words such as `pass` are preferred, and the target can be a small leaf handler because the payload itself may be only one print. Starting from that target excludes the anti-tamper checker handlers, decoy branches and bootstrap statements before it from the output. If no such path exists it uses the root entry directly; `--main-entry` overrides this.

## 6. Lifting and reconstruction

Handler bodies are parsed to an AST. A symbolic lifter walks each handler and:

- resolves registers, cells, globals and constants;
- folds expressions and constant decodes;
- records assignments, call statements, returns and conditional branches as goto blocks;
- preserves register writes that are observable across handlers.

Liveness analysis removes pure dead register stores. Text cleanup folds constant tables, inlines safe temporary variables, removes redundant `unpack` braces, converts index syntax to dot syntax, and drops empty control flow.

The reconstruction pass builds a CFG from goto targets, computes dominators/backedges to recognize loops and exits, detects numeric and generic `for` loops from loop headers, converts remaining branches into `if`/`elseif`/`else`, and renders clean Luau with generated variable/function names. The original author's names and formatting are unrecoverable because the obfuscator discards them.
