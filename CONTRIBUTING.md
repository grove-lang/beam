# Contributing to Beam

Beam’s goal is a small, explicit package tool that stays separate from the
Grove compiler. Contributions are welcome when they preserve that boundary.

## Before opening a pull request

1. Read [docs/architecture.md](docs/architecture.md) and
   [docs/cache.md](docs/cache.md).
2. Keep package policy in Beam. Do not add manifest discovery, dependency
   resolution or registry logic to `gvc`.
3. Keep raw compiler process construction inside `src/toolchain/gvc.gv`.
4. Add a regression for every behavior change.
5. Run the static check:

   ```sh
   ruby scripts/check.rb --static
   ```

6. With a Grove toolchain installed, run:

   ```sh
   ruby scripts/ci.rb --require-toolchain
   ```

## Grove source style

- Format return types as `) -> Type`.
- Prefer explicit `Result` and `Option` handling over hidden fallbacks.
- Keep module imports rooted with `root:`; do not make behavior depend on the
  current working directory.
- Public APIs need `///` documentation that explains ownership, failure and
  policy behavior.
- Avoid special cases based on package, directory or tool names. Model the
  invariant instead.

## Pull request scope

Keep changes reviewable. Refactors should be separate from semantic changes
unless the refactor is required to make the semantic change safe. Include the
user-visible behavior and the regression command in the pull request body.

By contributing, you agree that your contributions are licensed under the
Apache License 2.0.
