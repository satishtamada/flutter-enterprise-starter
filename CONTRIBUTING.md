# Contributing

Thanks for helping improve the Flutter Enterprise Starter. The root app, Pub Workspace, Melos scripts, shared theme/design-system boundary, and feature presentation entry points are implemented. Business behavior and most infrastructure modules remain scaffolds.

## Before opening a change

- For a large architecture or dependency change, open an issue first and describe the use case, affected module boundary, alternatives, and migration impact.
- Check the architecture and security docs before introducing a package or changing auth, storage, navigation, or environment policy.
- Do not add dependencies without a concrete requirement, compatibility review, and maintainer agreement.
- Never include secrets, production credentials, real user data, local configuration, or generated platform artifacts.

## Development commands

```sh
dart pub get
dart run melos run format
dart run melos run analyze
dart run melos run test
```

## Change standards

- Keep changes scoped and preserve package dependency direction.
- Add or update tests for behavior, especially auth/session, error mapping, persistence, and localization changes.
- Keep domain contracts independent of Flutter plugins, HTTP clients, JSON DTOs, and database rows.
- Use immutable screen state and localized user-visible strings.
- Do not log secrets or raw request/response payloads. Redact diagnostics by construction.
- Update relevant docs when changing a contract, setup instruction, security assumption, or release workflow.

## Pull requests

Use the pull request template. Explain the behavior change and architectural impact, list tests/checks actually run, link related issues, and include screenshots only when they contain no sensitive data. Maintainers may request a smaller change or an architecture decision record before merging.

## Code of conduct and security

All contributors are expected to follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Report vulnerabilities privately using the process in [SECURITY.md](SECURITY.md), not in a public issue.
