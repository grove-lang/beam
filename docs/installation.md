# Installation and bootstrap

Beam is distributed as source and builds itself with an installed Grove
toolchain. It intentionally does not embed Grove, `gvc`, the standard library,
target packs or LLVM.

## Requirements

- a recent Grove installation exposing `grove` and `gvc` on `PATH`;
- a `gvc` version with `compile`, `check` and `--depfile` support;
- Ruby 3.1 or later for repository automation; and
- a POSIX shell for the `bootstrap` entrypoint.

## Bootstrap

```sh
./bootstrap
```

The shell entrypoint delegates to `scripts/bootstrap.rb`. The Ruby script:

1. compiles `src/main.gv` directly with `grove` into `build/bootstrap/beam`;
2. runs that executable against this repository’s `Beam.toml`; and
3. produces `build/debug/beam` through Beam’s own package path.

The result is a self-hosted build, not a copied compiler binary.

## Alternate toolchain paths

```sh
GROVE=/path/to/grove BEAM_GVC=/path/to/gvc ./bootstrap
```

`GROVE` is only used for stage zero. `BEAM_GVC` is passed to the self-hosted
stage as the raw compiler program. Neither variable changes package semantics.

## Verify a checkout

```sh
ruby scripts/check.rb --static
ruby scripts/bootstrap.rb --no-exec
build/debug/beam --version
build/debug/beam check
```
