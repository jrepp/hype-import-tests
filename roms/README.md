# ROM Acceptance Fixtures

This directory records ROM fixtures used for StackImport and mac-rom-atlas
acceptance testing. ROM bytes are not committed here. Populate local test
machines from an independently obtained ROM archive, then verify each file
against `manifest.tsv` before running ROM-mode tests.

Reference archive:

```text
https://www.macintoshrepository.org/7038-all-macintosh-roms-68k-ppc-
```

The entries in `manifest.tsv` are restricted to Old World ROMs that are already
validated by the local mac-rom-atlas dataset:

```text
~/d/mac-rom-atlas/atlas/maps/supermario-rom-analysis/roms.tsv
```

Suggested local layout:

```text
roms/old-world/2mb/<ROM filename>
roms/basiliskii/Quadra-900.rom
```

Do not add ROM binaries to Git. The manifest carries file size, CRC32, SHA-256,
and the mac-rom-atlas relative path needed to verify local copies.
