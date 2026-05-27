# Hype Import Tests

Canary HyperCard stack archives for testing Hype's classic stack importer.

These files are selected from the local Pantechnicon mirror because they stress
different importer paths: large card tables, dense part graphs, bitmap-heavy
stacks, and script-heavy stacks. The archives are intentionally kept in their
original `.sit` / `.hqx` form so import tests exercise archive extraction plus
stack conversion.

## Canaries

| Archive | Representative stack | Purpose |
| --- | --- | --- |
| `canaries/graphics/autoPainter.hqx` | `auto-painter.hc` | Graphical paint stack: 10 cards, 153 parts, 10 images, about 255 KB imported image payloads. |
| `canaries/graphics/visualEffectStack.hqx` | `Visual Effect Stack` | Compact graphics/effects stack: 3 cards, 4 images, about 89 KB image payloads. |
| `canaries/games/squirt.hqx` | `Squirt 3.1` | Extreme bitmap/card-count stress case: 800 cards, 918 parts, 800 images, about 8 MB image payloads. |
| `canaries/games/hyperGames.hqx` | `HyperGames` | Large object/script game collection: 89 cards, 1291 parts, 29 images, 437 scripts. |
| `canaries/games/fawn.hqx` | `Fawn` | Large script/object game canary: 194 cards, 1980 parts, 25 images, 1166 scripts. |
| `canaries/antivirus/virusReference.sit` | `Virus Reference 2.1.6` | Balanced real-world stack: 20 cards, 143 parts, 21 images, about 169 KB image payloads. |
| `canaries/collaboration/CCVSF.sit` | `DOCUMENTS`, `CHRONOLOGIE`, etc. | Large multi-stack archive with high card counts and larger 832x624 stacks. |
| `canaries/collaboration/groupware.sit` | `Spell - the myth`, `digital watch`, etc. | Multi-stack archive with graphical prototypes and scripted groupware examples. |

## ROMs

The `roms/` section records manifest-only ROM fixtures for StackImport ROM-mode
acceptance tests. ROM bytes are not committed. Populate local copies from an
independently obtained source such as:

```text
https://www.macintoshrepository.org/7038-all-macintosh-roms-68k-ppc-
```

Only Old World ROMs already validated by
`~/d/mac-rom-atlas/atlas/maps/supermario-rom-analysis/roms.tsv` are listed in
`roms/manifest.tsv`. Verify size, CRC32, and SHA-256 before using local ROM bytes
in test runs.

## Expected Use

Extract the canaries into a parallel local tree:

```bash
scripts/extract-canaries.sh --clean
```

This creates `uncompressed/` with the same category and archive basename layout
as `canaries/`. For example, `canaries/games/squirt.hqx` extracts under
`uncompressed/games/squirt/`.

The script writes native macOS resource forks by default so importer scans only
see likely stack data files. To preserve resource forks as visible `.rsrc`
sidecars, run:

```bash
scripts/extract-canaries.sh --clean --forks visible
```

From the Hype checkout:

```bash
swift build --product hypetalk
.build/arm64-apple-macosx/debug/hypetalk --import-corpus /path/to/hype-import-tests/canaries
.build/arm64-apple-macosx/debug/hypetalk --import-corpus /path/to/hype-import-tests/uncompressed
.build/arm64-apple-macosx/debug/hypetalk --import-corpus /path/to/hype-import-tests/canaries --output-dir /path/to/hype-import-tests/import-runs/latest
```

For a single archive or extracted stack candidate:

```bash
.build/arm64-apple-macosx/debug/hypetalk --import-hypercard /path/to/stack
.build/arm64-apple-macosx/debug/hypetalk --import-hypercard /path/to/stack --output /path/to/stack-imported.hype
```

The corpus command emits tab-separated import metrics:

```text
status  cards  backgrounds  parts  images  imageBytes  scripts  width  height  sourceBytes  stackName  path
```

## Notes

- These are import fixtures, not converted `.hype` documents.
- Extraction requires `unar`; install it with `brew install unar`.
- Some archive members may be non-stack support files; a robust test runner
  should report those as skipped or failed candidates without failing the whole
  corpus run.
- The canary metrics in `manifest.tsv` were measured with Hype's stackimport C
  bridge during initial selection.
