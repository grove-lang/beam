## Summary

Describe the user-visible change and the invariant it preserves.

## Validation

- [ ] `ruby scripts/check.rb --static`
- [ ] `ruby scripts/ci.rb --require-toolchain` when Grove is available
- [ ] Added or updated regression coverage

## Boundary check

- [ ] No package policy was added to `gvc`
- [ ] Raw compiler command construction remains in `src/toolchain/gvc.gv`
- [ ] Cache behavior remains depfile-driven
