# Testing

## Static repository contract

```sh
ruby scripts/check.rb --static
```

This validates repository layout, documentation coverage for public Grove APIs,
manifest naming, source formatting, licensing and absence of generated build
output.

## Full integration

```sh
ruby scripts/ci.rb --require-toolchain
```

The integration path bootstraps Beam, self-builds it, checks the repository,
builds it twice to exercise the cache, and runs its package tests. It requires
an installed Grove toolchain with `--depfile` support.
