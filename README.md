# Beam

[![CI](https://github.com/grove-lang/beam/actions/workflows/ci.yml/badge.svg)](https://github.com/grove-lang/beam/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

**Beam** is the self-hosted package build tool for Grove. It owns package
selection, `Beam.toml`, local dependency roots, profiles, artifacts, tests,
scaffolding and a dependency-accurate incremental cache. The Grove compiler
remains a direct compiler: Beam invokes only the explicit `gvc compile` and
`gvc check` actions.

> Beam is its own repository. It does not vendor the Grove compiler, the Grove
> standard library, a target pack, or LLVM. Install Grove first, then bootstrap
> Beam against the installed `grove` and `gvc` commands.

## Quick start

```sh
# Requires grove and gvc on PATH.
git clone https://github.com/grove-lang/beam.git
cd beam
./bootstrap

# The self-hosted executable.
build/debug/beam --help
build/debug/beam build
```

`bootstrap` uses one direct Grove compilation to produce
`build/bootstrap/beam`. That stage reads `Beam.toml` and builds the normal
self-hosted executable at `build/debug/beam`.

Use explicit toolchain paths when necessary:

```sh
GROVE=/opt/grove/bin/grove BEAM_GVC=/opt/grove/bin/gvc ./bootstrap
```

## A small manifest with room to grow

A package starts with only its identity:

```toml
[package]
name = "hello"
version = "0.1.0"
```

Beam supplies stable defaults:

| Setting | Default |
| --- | --- |
| entry source | `src/main.gv` |
| artifact root | `build/` |
| selected profile | `debug` |
| debug optimization | `0` |
| release optimization | `3` |

Override only what differs:

```toml
[build]
entry = "tools/generate.gv"
target-dir = "out"
profile = "release"

[profile.release]
opt-level = 2
warnings-as-errors = true

[dependencies]
shared = "../shared"
```

Read the full schema in [docs/manifest.md](docs/manifest.md).

## Commands

```text
beam build
beam run [-- arguments...]
beam check
beam test
beam clean
beam new <name> [directory]
beam init [directory]
```

Beam prints color-aware, Cargo-inspired status by default:

```text
   Compiling beam v0.1.0-beta (/work/beam)
    Finished `debug` profile [unoptimized + debuginfo] target(s) in 42ms
```

Use `--no-color` for plain terminal output. `--silent`, `--quiet` and `-q`
suppress Beam status lines while preserving compiler diagnostics and the output
of programs run by `beam run` and `beam test`.

## Correct cache behavior

Beam does **not** crawl a workspace to decide whether a build is fresh. During
compilation it asks `gvc` to write the canonical module graph to a depfile. The
cache then fingerprints the resolved sources, manifest, compiler identity,
profile, artifact kind, import roots and effective compiler options.

This keeps `node_modules`, editor metadata and unrelated large directories out
of the build path entirely. See [docs/cache.md](docs/cache.md).

## Repository layout

```text
beam/
├── Beam.toml
├── bootstrap                 portable shell entrypoint
├── scripts/                  Ruby bootstrap, CI, archive and checks
├── docs/                     user and maintainer documentation
├── examples/                 minimal package examples
├── tests/                    integration fixtures
├── src/
│   ├── cache/                depfile-driven incremental cache
│   ├── cli/                  parsing and dispatch
│   ├── commands/             package and scaffold operations
│   ├── core/                 stable data and diagnostics
│   ├── manifest/             strict Beam.toml schema
│   ├── path/                 path policy
│   ├── toolchain/            typed gvc adapter
│   └── ui/                   terminal presentation
└── .github/                  CI, release and issue templates
```

The architecture and layering rules are documented in
[docs/architecture.md](docs/architecture.md).

## Development

```sh
ruby scripts/check.rb --static
ruby scripts/bootstrap.rb --no-exec
ruby scripts/ci.rb --require-toolchain
```

The static check needs only Ruby. The full integration check requires an
installed Grove toolchain with `gvc --depfile` support.

## License

Copyright 2026 aktty. Licensed under [Apache-2.0](LICENSE).
