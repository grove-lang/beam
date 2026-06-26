# Security policy

## Reporting a vulnerability

Please do not open a public issue for a suspected security vulnerability.
Report it privately through the security contact configured for the
`grove-lang/beam` repository, including:

- the affected Beam version or commit;
- a minimal reproducer;
- expected and observed behavior;
- impact assessment; and
- any suggested mitigation.

Reports are acknowledged as soon as practical. Public disclosure is coordinated
after a fix or mitigation is available.

## Scope

Beam executes `gvc` and package binaries intentionally. Vulnerabilities in
path handling, command construction, cache state, manifest parsing and archive
creation are in scope. The Grove compiler and standard library are maintained
as separate projects; report their defects to their respective repositories.
