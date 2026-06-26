# `Beam.toml`

`Beam.toml` is case-sensitive. Beam recognizes exactly that filename; it does
not fall back to `beam.toml` or any other spelling.

## Minimal manifest

```toml
[package]
name = "hello"
version = "0.1.0"
```

`name` may contain ASCII letters, digits, `-` and `_`. `version` is a non-empty
string. Beam’s manifest schema is strict: unsupported fields fail early instead
of being silently ignored.

## `[build]`

| Field | Type | Default |
| --- | --- | --- |
| `entry` | relative `.gv` path | `src/main.gv` |
| `target-dir` | relative path | `build` |
| `target` | target triple | selected Grove target |
| `profile` | `debug` or `release` | `debug` |

Manifest-owned paths cannot be absolute and cannot escape the package root.

## Profiles

```toml
[profile.debug]
opt-level = 0
debug = true
warnings-as-errors = false

[profile.release]
opt-level = 3
debug = false
warnings-as-errors = true
```

All fields are optional. `opt-level` is an integer from `0` through `3`.
The selected profile may be overridden by `--debug`, `--release`, `--profile`
or `--opt-level`.

## Local dependencies

```toml
[dependencies]
shared = "../shared"
format = { path = "../format" }

[dev-dependencies]
testkit = "../testkit"
```

Only local path dependencies exist today. A dependency root is normalized before
cycle detection and compiler invocation. Dependencies provide import roots; Beam
does not implement a registry or reproduce Grove module resolution.
