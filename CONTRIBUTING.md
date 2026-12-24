# Contributing

## Tests cover every line

Line coverage of the app (`lib`) and the SDK (`packages/coolify_sdk/lib`) is 100 % and stays there. CI and the release both fail below it, and also when no test loads a file at all.

```bash
flutter test --coverage --coverage-package '^coolify_(mobile|sdk)$' && python3 tool/check_coverage.py --min 100
```

- New code comes with its tests in the same commit. Never lower `--min`.
- A line no test can reach is usually dead. Delete it instead of testing it.
- Test what the user sees or what is sent to Coolify. A test that only runs a line and checks nothing does not count, even though the number cannot tell.
- `// coverage:ignore-line` is for a line that cannot run in a test, such as `exit(0)`, or that the compiler wants but nothing reaches. Say why in a comment beside it.
- `const` constructors are not counted. They have no body, and Flutter reports them differently from run to run.
- The generated client in `packages/coolify_api` is not counted.
