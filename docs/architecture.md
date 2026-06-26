# Architecture

Beam is divided by responsibility rather than by command name:

```text
src/core/       stable records, enums and diagnostics
src/path/       package-root and dependency path policy
src/manifest/   strict Beam.toml decoding and dependency graph collection
src/toolchain/  the only raw gvc command-construction boundary
src/cache/      depfile parsing and cache state publication
src/commands/   build, run, check, test, clean, new and init
src/cli/        command-line syntax, help and dispatch
src/ui/         color, quiet mode and status presentation
```

## Non-negotiable boundaries

- Beam owns package behavior. `gvc` remains a direct compiler.
- `src/toolchain/gvc.gv` is the only source file that constructs `gvc` commands.
- `src/cache/depfile.gv` reads compiler-provided graphs; it never discovers
  sources by walking the workspace.
- Commands do not format ANSI sequences. Terminal presentation lives in `ui`.
- The manifest loader validates schema and returns data; it never launches a
  process or prints a status line.

These boundaries make the toolchain testable and keep future features from
turning the compiler into another package manager.
