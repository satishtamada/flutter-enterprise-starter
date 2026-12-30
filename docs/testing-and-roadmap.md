# Testing, roadmap, and public release

## Test strategy

Test at the narrowest boundary that proves the behavior. Use fakes for domain contracts, controlled adapters for transport, temporary/in-memory databases, and platform-channel mocks for plugin behavior. Avoid tests that call production services or require secrets.

| Test level | What to verify | Location / technique |
|---|---|---|
| Pure unit | Entities/value objects, use-case decisions, error mapping, format/parse helpers, validation and debounce behavior. | `packages/<module>/test/domain/` or `test/`; deterministic clocks and no Flutter binding where possible. |
| Repository | DTO-to-domain mapping, source selection, cache freshness/expiry, offline behavior, errors, logout cleanup. | Feature `test/data/`; fake API/DAO/token-store ports. |
| API/transport | Dio base URL/timeouts, serialization, redacted error mapping, cancellation, auth exclusions, retry policy. | `core_network/test/`; use a fake Dio adapter or local in-process server, never production network. |
| Token/session | Restore on cold start, absent/expired credential, rotation persistence, permanent/transient failure distinctions, logout race, session generation invalidation. | `authentication/test/data/` and use-case tests with controllable fakes. |
| Refresh concurrency | Multiple simultaneous 401s cause exactly one refresh; all replay at most once with the new generation; stale refresh cannot restore a logged-out session; one 403 causes no refresh. | Deterministic async test with a gated fake refresh endpoint and request counter. |
| Database | DAO queries, constraints, transaction rollback, migration from supported prior schemas, cache TTL and cleanup. | `core_database/test/`; isolated temporary or in-memory database for each test. |
| Provider | Loading/data/error transitions, invalidation, disposal/cancellation, dependency overrides, no unnecessary session leakage. | Feature `test/presentation/providers/` with `ProviderContainer` and overrides. |
| Widget | Screen states, accessible labels/actions, navigation intents, validation, design-system behavior and theme/localization variants. | Feature `test/presentation/`; `WidgetTester`, fake repositories, no live platform service. |
| Biometric plugin | Availability, enrollment/no-enrollment, success, cancellation, lockout, device-credential fallback, secure-storage sequencing. | Mock platform channel or plugin interface; validate actual prompts and access control separately on physical Android/iOS devices. |
| Integration | App bootstrap, flavor config selection, login/restore/logout navigation, deep links, persistence and critical flows. | `integration_test/`; controlled test backend/test accounts, platform matrix as practical. |
| Security/platform | Release config has no cleartext/dev endpoint, log redaction, backup exclusions, Keychain/Keystore behavior, screenshot policy, pinning recovery if enabled. | CI artifact/config inspection plus manual device testing and release checklist. |

Use readable fixtures without real tokens/PII. For sensitive-flow tests, assert that captured logs, errors, analytics events, and provider state do not contain sentinel secrets. Tests must not print full request/response data when failing.

## Quality gates

### Workspace gates

```sh
dart pub get
dart run melos run format
dart run melos run analyze
dart run melos run test
```

Melos runs format/analyze across all workspace packages and tests only in packages with a `test/` directory. Add package-specific tests alongside each implementation. The configured localization generator runs from `packages/core/core_localization` with `flutter gen-l10n`; generated files are never manually edited. Add integration tests and Android/iOS build jobs when platform flavors are implemented; run release signing only in a protected release workflow.

Minimum merge gates:

- Format and analyzer pass without ignored errors, warnings, or newly introduced infos.
- Unit/widget/repository tests pass; new pure logic has focused tests.
- Critical auth/session and single-flight concurrency tests pass.
- No secrets are committed; dependency and secret scanning is enabled in the public repository.
- App and package dependencies obey the architecture map; no feature-to-feature imports.
- Release build configuration never resolves development endpoints/config.
- Database schema changes include migration tests.
- User-visible strings are localized; accessibility states are verified in affected widgets.

Coverage is a trend signal, not the quality objective. Require strong behavior coverage for security/session policies rather than imposing a misleading global percentage before the module set is stable.

## GitHub repository shape

```text
pubspec.yaml                    # current root Flutter app + `workspace:` and `melos:` configuration
README.md
LICENSE                         # pending owner decision; do not imply reuse rights before adding one
CONTRIBUTING.md
CODE_OF_CONDUCT.md
SECURITY.md
CHANGELOG.md
analysis_options.yaml
docs/
  architecture.md
  security-and-auth.md
  platform-foundation.md
  testing-and-roadmap.md
.github/
  ISSUE_TEMPLATE/
    bug_report.yml
    feature_request.yml
    config.yml
  PULL_REQUEST_TEMPLATE.md
  workflows/
    ci.yml
```

**Melos configuration note:** Current Melos 8 reads workspace configuration from the `melos:` section of root `pubspec.yaml`; Dart Pub Workspace membership is declared there with the `workspace:` key as well. A separate `melos.yaml` is not the recommended current configuration. The workspace and Melos scripts are configured; feature-specific scripts should be added only as their packages gain tests or code generation.

## Phased implementation roadmap

### Phase 0 — Architecture and policy approval

- Review package graph, storage classification, auth backend semantics, route/session behavior, and licensing.
- Decide supported minimum Android/iOS versions, account/session timeout policy, cache retention, analytics consent, and environment endpoint ownership.
- Record decisions in docs before code so adapters follow the actual backend contract.

### Phase 1 — Workspace and quality foundation (implemented)

- Dart Pub Workspace membership, current Melos root configuration, and package scripts are in place.
- Core and feature package manifests and public barrels establish the initial package graph.
- The app uses Riverpod/GoRouter composition and a dashboard shell; existing platform projects remain at the repository root.
- Module behavior, package-level tests, environment/flavor wiring, and device launch validation remain follow-up work.

### Phase 2 — App shell and cross-cutting UI

- The shell uses persisted system/light/dark theme and English/Hindi language preferences; Settings exposes camera, location, and notification permission status and request actions.
- Complete environment-aware bootstrap and provider composition around the existing GoRouter shell and Material 3 theme/design-system starter.
- Extend generated localization to any future user-facing features and continue accessibility, loading/error/empty state coverage.

### Phase 3 — Security and authentication

- Build secure-store abstraction and native configuration, auth APIs/repository/use cases, session restoration, login/logout, refresh coordinator, and lifecycle timeout.
- Test 401 concurrency, token rotation, transient/permanent failures, logout races, redaction, cold start, and device-level secure storage.
- Integrate biometric unlock only after platform policies and fallback behavior are agreed.

### Phase 4 — Feature slices

- The dashboard product catalog fetches DummyJSON products, persists the latest collection in Drift, and falls back to cached products with a stale-data indicator when the request fails.
- Broader settings, profile, and any additional dashboard tab/deep-link behavior remain follow-up feature work.
- Each feature lands with domain/data/presentation tests and only public route/API exports; add cache invalidation when a feature's data lifecycle requires it.

### Phase 5 — Environment/platform/release hardening

- Configure four Android product flavors and iOS schemes, app identifiers, icons, Firebase selection if applicable, and protected signing.
- Add config/artifact inspection, release obfuscation/symbol retention, platform security configuration, and dependency/security scanning.
- Run device tests for Android and iOS; validate migration upgrade paths and crash reporting redaction.

### Phase 6 — Public adoption

- Select and add a license, finalize maintainer/security contacts, document tested toolchain and platform minimums, and publish first release notes.
- Verify setup from a clean clone, issue templates, pull request flow, CI badges/status, roadmap, and security disclosure process.

## Public release checklist

### Product and architecture

- [ ] README accurately distinguishes implemented modules from planned architecture.
- [ ] Dart workspace and Melos config use current compatible syntax and one authoritative membership source.
- [ ] Package graph is acyclic; no feature imports another feature's internals; domain has no plugin/network/database dependency.
- [ ] Feature route contributions are composed by the app; deep links, shell stacks, logout redirects, and restoration are tested.
- [ ] Stack/package versions and minimum Flutter/Dart/Android/iOS versions are stated and verified from a clean clone.
- [ ] Roadmap and contribution instructions match actual repo commands.

### Security and platform

- [ ] Backend auth/refresh/revocation semantics and terminal-versus-transient failures are implemented and covered by tests.
- [ ] Concurrent 401 requests issue a single refresh; refresh replay is limited; refresh/logout races cannot restore stale sessions.
- [ ] Tokens/secrets are absent from UI/provider state, logs, analytics, crash reports, route data, preferences, database, and git history.
- [ ] Secure-storage behavior, backup exclusions, Keychain/Keystore policy, biometric enrollment changes, and logout deletion were checked on physical devices.
- [ ] Production build fails closed on missing/mismatched environment configuration and contains no dev endpoints/config.
- [ ] TLS, certificate pinning if used, pin rotation/recovery, network security config, signing, obfuscation, symbols, and screenshot policy are reviewed.
- [ ] Root/jailbreak and client-side checks are described as limited signals, never guarantees.
- [ ] Analytics/diagnostics collection has privacy review, consent policy if required, and redaction tests.

### Quality and data

- [ ] Format, analyzer, unit, widget, repository, provider, API, database migration, auth concurrency, and integration gates pass.
- [ ] Database migration upgrades from every supported released schema; TTL, offline behavior, and logout cleanup are specified.
- [ ] Localization generation is reproducible; English, Telugu, Hindi, fallback, number/date formats, text scale, and RTL behavior are tested.
- [ ] Accessibility semantics, contrast, keyboard/focus, touch targets, and larger text are checked.
- [ ] CI tests from a clean checkout, scans dependencies/secrets, and never prints credentials.

### Public repository operations

- [ ] **License selected and added**; until then, do not claim unrestricted use/reuse rights.
- [ ] `SECURITY.md` points to an enabled private reporting channel and names a maintained contact/process.
- [ ] Code of conduct and contribution process have maintainers and enforcement details.
- [ ] Changelog/release/version policy and supported branches are defined.
- [ ] Issue forms and pull request template are tested; CI branch protection requires the intended checks.
- [ ] No `local.properties`, keys, keystores, service credentials, local overrides, or personal data are tracked.
- [ ] Setup and tests succeed on a clean machine using documented stable tools; Android and iOS release builds have been reviewed.
