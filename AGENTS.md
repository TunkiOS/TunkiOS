# AGENTS.md

## Commits
- One commit per file. For mass renames or moves, one commit per folder,
  group or module.
- No commit trailers and no attribution lines. Do not commit until asked.
- Commit and PR text must not name tools, assistants, other consumers or
  upstream projects.

## Clean room
- Clean-room reimplementation only: never copy Apple SDK, Xcode or other
  proprietary files, code or prose. Changes to the base tree are commits
  on the `tunki` branch of the `external/darwin` submodule, then a bump of
  the submodule here.
- Goal: ABI compatibility with Darwin macOS. C, ObjC and Swift frameworks
  are reimplemented in Swift, using `@objc` and `@c`.
- MIT licensed. Before merging, scan new code for anything that breaks
  these rules (copied code or prose, Xcode or SDK license terms, DMCA risk).

## Documentation
- Every public declaration has a Swift doc comment, even if minimal. The
  text is original, not copied from Apple. Generated stubs are exempt.
