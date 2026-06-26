# Bootstrap model

Beam has one deliberate bootstrap edge:

```text
grove build src/main.gv  →  build/bootstrap/beam
build/bootstrap/beam build  →  build/debug/beam
```

The first command is direct compilation. The second command reads the same
minimal `Beam.toml` that normal users do, exercises manifest loading, profiles,
toolchain command construction and the depfile cache, and produces the normal
artifact.

This means changes to Beam’s package behavior are tested by building Beam
itself. It does not mean Beam contains the Grove compiler. Grove remains an
external prerequisite and can be upgraded independently.
