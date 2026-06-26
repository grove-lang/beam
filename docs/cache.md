# Dependency cache

Beam’s cache is intentionally compiler-driven. It relies on `gvc --depfile`,
which writes the compiler’s already-resolved module graph after imports have
been resolved. Beam does not recursively scan the package root.

For an executable artifact `build/debug/app`, Beam stores:

```text
build/debug/app
build/debug/app.d
build/debug/app.beam-cache
```

The depfile is a `gvc-depfile-v1` document containing canonical source paths.
The sidecar cache state stores a fingerprint derived from:

- the raw compiler identity;
- the resolved module source contents;
- the exact `Beam.toml` contents;
- package and dependency import roots;
- profile, target, artifact kind and output path; and
- effective compiler flags.

Any unreadable, malformed or absent cache input is a **miss**, never a fatal
cache error. Beam recompiles and lets `gvc` remain the source of truth.

This design deliberately avoids name-based folder exclusions. A workspace can
contain `node_modules`, `.git`, generated trees or any other large directory;
none are traversed merely because Beam is checking freshness.
