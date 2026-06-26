# Releasing Beam

1. Update the version in `Beam.toml`, `src/core/model.gv` and `CHANGELOG.md`.
2. Run `ruby scripts/ci.rb --require-toolchain` with the intended Grove release.
3. Create an annotated tag named `v<version>`.
4. Push the tag. The release workflow verifies version/tag parity, creates a
   source archive and publishes it with GitHub CLI.

For a local source archive:

```sh
ruby scripts/archive.rb
```

The archive excludes `.git`, `build`, `dist`, caches and crash dumps. It does
not include Grove sources or any toolchain component.
