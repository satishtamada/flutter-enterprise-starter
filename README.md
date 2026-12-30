# Flutter Enterprise Starter

A backend-agnostic Flutter starter with a runnable Dart Pub Workspace, an app composition root, shared theme/design-system foundations, and feature package entry points.

> **Status:** The workspace, navigation shell, DummyJSON sign-in, secure refresh-token storage, session restoration, profile display, API-backed dashboard products with an offline Drift cache, persisted theme and English/Hindi language selection, and camera/location/notification permission controls are implemented. Broader app preferences and production flavors remain scaffolds.
>
> **License:** Not selected. This repository is not yet licensed for reuse or redistribution. Select and add a license before public release.

## What this starter is for

- Android and iOS apps with development, QA, staging, and production environments.
- Feature-first packages for authentication, dashboard, settings, and profile.
- A Clean Architecture boundary between UI, domain rules, and external data sources.
- Testable networking, token refresh, secure storage, local persistence, localization, and navigation.
- A gradual adoption path that avoids turning every widget or class into its own package.

It is a generic mobile foundation, not a banking product, backend contract, or security guarantee. Teams must adapt its authentication protocol, data-retention policy, and platform configuration to their own threat model and backend.

## Architecture at a glance

```mermaid
flowchart TB
  App["Flutter app (repository root)<br/>composition root + routes"] --> Features["Feature packages<br/>authentication · dashboard · settings · profile"]
  App --> Core["Core packages"]
  Features --> Core
  subgraph Core
    Common["common"]
    Network["network"]
    Security["security"]
    Storage["storage + database"]
    UI["design system + theme + localization"]
    Ops["utils + analytics"]
  end
  Network --> Common
  Network --> Security
  Storage --> Common
  UI --> Common
  Ops --> Common
  Features -. "never import another feature's internals" .-> Features
```

The application composes independent feature packages and core modules. Feature domain rules do not depend on Flutter widgets, Dio, storage plugins, or other features. The existing Android/iOS projects stay at the repository root alongside the app host; package boundaries live under `packages/`. More detailed diagrams and dependency constraints are in [docs/architecture.md](docs/architecture.md).

## Recommended stack

Version snapshot checked against the official Flutter/Dart release feeds and Pub package metadata on **2026-12-29**. Treat these as a compatible starting baseline, not a permanent pin; re-resolve and test the complete graph together during implementation.

| Area | Baseline | Why |
|---|---|---|
| Flutter / Dart | Flutter **3.50.4 stable** / Dart **3.14.5** | Current stable SDK baseline; [Flutter SDK archive](https://docs.flutter.dev/install/archive) and [Dart stable archive](https://storage.googleapis.com/dart-archive/channels/stable/release/latest/VERSION). |
| State + DI | [`flutter_riverpod` 3.5.0](https://pub.dev/packages/flutter_riverpod/versions/3.5.0) | One provider system for state, async work, and dependency injection; no service locator. |
| HTTP | [`dio` 5.12.0](https://pub.dev/packages/dio/versions/5.12.0) | Interceptors, cancellation, adapters, and explicit transport configuration. |
| Navigation | [`go_router` 18.2.1](https://pub.dev/packages/go_router/versions/18.2.1) | Declarative routes, deep links, redirects, and shell routes. |
| Immutable models / JSON | [`freezed` 4.0.3](https://pub.dev/packages/freezed/versions/4.0.3), [`json_serializable` 6.15.2](https://pub.dev/packages/json_serializable/versions/6.15.2) | Generated immutable data models and explicit JSON conversion; keep wire DTOs separate from domain entities. |
| Code generation | [`build_runner` 2.17.2](https://pub.dev/packages/build_runner/versions/2.17.2) | Used only for selected generators; generated output is never hand-edited. |
| Secure storage | [`flutter_secure_storage` 11.2.0](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0) | OS-backed secure-storage integration for small secrets; not a database or authorization system. |
| Local database | [`drift` 2.36.0](https://pub.dev/packages/drift/versions/2.36.0), [`drift_flutter` 0.3.1](https://pub.dev/packages/drift_flutter/versions/0.3.1) | Typed SQLite, SQL, relations, transactions, migrations, and testable DAOs. |
| Preferences | [`shared_preferences` 2.5.6](https://pub.dev/packages/shared_preferences/versions/2.5.6) | Small, non-sensitive preferences only. |
| Biometric/device auth | [`local_auth` 3.0.4](https://pub.dev/packages/local_auth/versions/3.0.4) | Platform prompt and device-authentication capability checks. |
| Localization | Flutter `flutter_localizations` + [`intl` 0.20.3](https://pub.dev/packages/intl/versions/0.20.3) | SDK localization delegates and locale-aware formatting. |
| Monorepo | [`melos` 8.11.1](https://pub.dev/packages/melos/versions/8.11.1) + Dart Pub Workspaces | Pub resolves workspace dependencies; Melos orchestrates package commands and release tasks. |
| Analysis | [`flutter_lints` 6.0.0](https://pub.dev/packages/flutter_lints/versions/6.0.0) + strict analyzer settings | Shared baseline for all packages and app targets. |

Riverpod is the only DI mechanism recommended. Drift is the default cache database; Isar is an alternative for predominantly document/object access. See the [stack trade-offs](docs/architecture.md#technology-decisions) and [persistence strategy](docs/platform-foundation.md#local-persistence).

The app currently uses Riverpod **3.3.2**, GoRouter **17.5.0**, and Drift **2.34.x** to remain compatible with the repository's Dart 3.11 / Flutter 3.41 toolchain. The stack table records newer recommended baselines for a future SDK upgrade. Melos 8 configuration and scripts live in the root `pubspec.yaml` alongside the Dart workspace declaration; a separate `melos.yaml` is not used.

## Target repository layout

```text
android/                          # existing host platform project
ios/                              # existing host platform project
lib/
  main.dart                       # ProviderScope bootstrap
  src/
    app.dart                      # MaterialApp.router + theme
    navigation/app_router.dart    # app-owned GoRouter composition
packages/
  core/
    core_common/                  # small pure-Dart primitives and typed errors
    core_network/                 # Dio clients, codecs, auth transport hooks
    core_security/                # secure credential and local-auth adapters
    core_storage/                 # non-sensitive preference port/adapter
    core_database/                # Drift database, DAOs, migrations
    core_design_system/           # public reusable UI components
    core_theme/                   # tokens and Material 3 themes
    core_localization/            # ARB resources and generated localization API
    core_utils/                   # narrowly scoped pure helpers
    core_analytics/               # event contract and opt-in adapters
  features/
    authentication/
    dashboard/
    settings/
    profile/
docs/
.github/
```

Each feature package groups `presentation/`, `domain/`, and `data/` internally and exports only its public feature API. The complete tree, package responsibilities, and allowed dependency graph are in [docs/architecture.md](docs/architecture.md#implemented-workspace-structure).

## Development commands

From the repository root:

```sh
dart pub get
dart run melos run analyze
dart run melos run test
dart run melos run format
```

The workspace includes all core and feature packages. `melos run test` currently targets packages that contain a `test/` directory. Add tests alongside each module as its implementation grows. See [docs/testing-and-roadmap.md](docs/testing-and-roadmap.md#quality-gates).

## Documentation map

- [Architecture and module contracts](docs/architecture.md)
- [Authentication, biometrics, and security](docs/security-and-auth.md)
- [Environments, persistence, localization, and design system](docs/platform-foundation.md)
- [Testing, roadmap, and release checklist](docs/testing-and-roadmap.md)
- [Contributing](CONTRIBUTING.md)
- [Security reporting](SECURITY.md)

## Getting started

1. Install Flutter and Dart compatible with the root SDK constraint (`Dart ^3.11.5`), plus Xcode/Android Studio for your target platform.
2. Clone the repository and run the workspace commands above.
3. Use the dashboard/profile/settings tabs. Open Profile and sign in with the DummyJSON demo account `emilys` / `emilyspass`; successful sign-in displays the returned profile.
4. Read the architecture documents and replace the demo endpoint/backend contract before using this as a production app.
5. Continue implementing remaining modules following the roadmap.

## Contributing and release readiness

Contributions should preserve the dependency direction and avoid introducing a package without a concrete boundary. Read [CONTRIBUTING.md](CONTRIBUTING.md), open an issue before a substantial design change, and use the pull request template. The release checklist explicitly leaves license selection, maintainer contacts, backend assumptions, platform signing, and a device-tested release build to repository owners.

## Roadmap

1. Replace the demo auth endpoint and implement backend-specific refresh coordination and route/session policy.
2. Complete core database, preferences, analytics, localization, and platform security implementations with focused tests.
3. Implement dashboard, settings, and profile behavior using established module contracts.
4. Add environment/flavor wiring, release controls, and public-release review.

See the detailed phased plan and checklist in [docs/testing-and-roadmap.md](docs/testing-and-roadmap.md).
