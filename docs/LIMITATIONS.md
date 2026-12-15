# Known Limitations and Unsupported Features

## Scope of support

The deobfuscator implements the VELOIX format layers confirmed from the uploaded research sample and variants represented by the synthetic fixtures in `tests/fixtures/`. It is not a generic Lua VM decompiler and does not claim universal compatibility across every future VELOIX build.

## Confirmed unsupported or lossy areas

1. **Original names are unrecoverable.** The obfuscator replaces source identifiers with numbered registers, cells and constants. The output uses generated names (`v1`, `fn1`, `fns.fn1`, `t1`, loop variables). Parameter names and formatting from the original script cannot be recovered.
2. **No runtime execution or behavior proof.** The tool only performs static analysis. It never executes the protected file or the output, so runtime behavior in Roblox or another Lua runtime is not verified. The sample output compiles with `luau-compile`, but compilation is only a syntax check.
3. **Format variants.** The parser assumes the VELOIX template shapes found in the sample:
   - handler functions have the six-argument `(_, U, B, R, P, X)` signature (or equivalent body references);
   - handler table keys use `[CONST[n]] = function(...)` where `CONST` is discovered as the dominant handler table name;
   - closures use the wrapper with local `H,G,S`, `H.s1={...}`, `S={...}`, and `G=CONST[entry]` loop;
   - the root wrapper contains `;G={names};H=CONST[entry]` and the VM loop.
   A VELOIX build that renames these wrapper variables or changes the wrapper structure may not be recognized, or may be rejected with a clear format/parse error.
4. **Handler instruction set.** The Lua parser and lifter support the expression/statement subset used by VELOIX VM handlers. If a handler uses unsupported Lua syntax or new VM operations, parsing can fail for that handler. Parse failures are reported as warnings, and root/main-entry parse failure aborts with a clear error rather than producing invalid output.
5. **Cipher parameter recovery.** Cipher parameters are inferred from source-ordered startup assignments to VM cells, then validated by text quality, with a permutation fallback. If encrypted entries are few or extremely short, different parameter triples can decrypt to similarly readable text; the tool may choose an ambiguous candidate. Supplying a richer file or using the confirmed startup assignment pattern avoids this.
6. **Decoded text validation.** Encrypted entries that are not valid or plausible text after decryption remain undecrypted and are reported in warnings. If later VELOIX builds encrypt non-text binary constants in the same table, those entries may be left raw.
7. **Control-flow fidelity.** Irreducible control flow, loops with multiple exits, or previously unseen dispatcher patterns can produce reconstruction warnings and simplified/approximate structure. Output was tested to compile for the sample and synthetic fixtures, but unusual graphs may need manual review.
8. **Main-entry detection is heuristic.** The success-path heuristic (`print` followed by a dispatcher target) is inferred from the sample's anti-tamper bootstrap. If a protected file has a different bootstrap layout, the tool falls back to the root entry; use `--main-entry INDEX` when the correct root-owned entry is known.
9. **No deobfuscation of code loaded at runtime.** URLs, `loadstring` calls, remote libraries, or other data fetched by the protected program are not followed or decoded. Only the uploaded file is analyzed.
10. **Output header comment.** The generated Lua output starts with `-- This file was deobfuscated by Proton Services | [v0.1-Beta]`. You can change it in `veloix/reconstruction.py`.

## Error handling behavior

- Non-VELOIX input raises `FormatError` (CLI exit code 1, message on stderr).
- Recognized VELOIX input with broken/unsupported payload encoding raises `DecodeError`.
- Missing or malformed root/handler structure raises `ParseError` or `FormatError`.
- Invalid `--main-entry` values (not a handler, or not owned by the root function) raise `UnsupportedFeature`.
- File read/write failures are reported with clear messages and non-zero exit codes; the CLI catches failures and does not print tracebacks for expected errors.

## Testing caveat

The automated test suite checks the full research sample and multiple synthetic fixtures with changed alphabets, cipher parameters, payload sizes, table sizes, closure cells and bootstrap layouts. Passing these tests demonstrates generalization across the transformations covered by those fixtures, not guaranteed compatibility with every unknown VELOIX version.
