# Command-line interface

## Package commands

```text
beam build [options]
beam run [options] [-- program-arguments...]
beam check [options]
beam test [options]
beam clean [options]
```

These commands discover `Beam.toml` from the current directory upward, unless
`--manifest-path <path>` is supplied.

## Scaffold commands

```text
beam new <name> [directory]
beam init [directory]
```

`new` creates `src/`, `tests/`, a minimal `Beam.toml` and a hello-world source.
`init` creates only a manifest in an existing directory.

## Common options

```text
--manifest-path <path>
--debug | --release | --profile <debug|release>
--opt-level <0..3>
--target <triple>
-o, --output <path>
-c
--emit <exe|obj|llvm-ir>
--Werror
--no-color
--silent, --quiet, -q
-v, --verbose
```

Compiler-specific arguments such as `-I`, `-L`, `-l`, `--link-arg` and
`--toolchain` are accepted only by package commands and are forwarded exactly
as given through the toolchain adapter.
