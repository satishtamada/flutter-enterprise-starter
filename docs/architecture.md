# Architecture and module contracts

## Technology decisions

Baseline package versions are listed in the [README](../README.md#recommended-stack) and were checked on 2026-12-29. The app currently resolves Riverpod 3.3.2 and GoRouter 17.5.0 for its installed SDK; the table's newer packages are candidates for an SDK upgrade, not current app dependencies. The committed workspace lockfile is the resolved app dependency graph.

| Decision | Recommendation and alternatives | Benefits / costs | Use it when / avoid |
|---|---|---|---|
| State and DI | Riverpod 3 (`flutter_riverpod`); do not add `get_it` as a second container. | Providers are composable, overrideable in tests, and handle async state; requires consistent provider conventions and can be overused. | Use `Provider` for dependencies, `Notifier`/`AsyncNotifier` for mutable screen/application state, and `FutureProvider`/`StreamProvider` for read-only async streams. Avoid one provider per trivial value or resolving dependencies from UI callbacks through global lookups. |
| DI alternative | `get_it` is a service locator; it can work for teams with an existing composition framework. | Simple imperative registration, but lookups hide dependencies and lifetime mistakes are easy. | Choose only when there is a concrete integration requirement; do not combine it with Riverpod registration for the same object. |
| HTTP | Dio; `package:http` is a smaller alternative for simple APIs. | Dio provides interceptors, cancellation, adapters, and centralized timeouts; interceptor ordering and retries require discipline. | Choose Dio for cross-cutting auth/error transport behavior. Do not let Dio types escape the data layer. |
| Navigation | GoRouter; Navigator 2 APIs are an alternative for specialized navigation stacks. | Route redirects, deep links, and shell/nested navigators fit an app shell; route refresh and restoration need explicit auth-state design. | Use app-owned router composition with feature route contributions. Do not let features instantiate global routers or reach into other feature routes. |
| Models | Freezed + json_serializable when immutable unions/value equality and generated JSON materially reduce risk; handwritten models are appropriate for tiny stable payloads. | Generated code avoids repetitive copy/equality/JSON errors; adds build tooling and generated files. | Separate DTOs from domain entities. Avoid serializing domain entities directly as wire contracts or hand-editing generated files. |
| Local database | Drift/SQLite; Isar is the alternative for an object/document-oriented store. | Drift provides SQL, transactions, relational queries, typed DAOs, migrations, and test utilities; SQL schema requires migration ownership. Isar is convenient for object graphs and reactive queries, but is less suitable when relational constraints, transparent SQL, or query portability matter. | Use Drift for cache/offline/queryable app data. Choose Isar only when the data model is naturally document-like and its schema/migration/toolchain fit is validated. Do not persist secrets in either by default. |
| Workspace | Dart Pub Workspaces are dependency-resolution authority; Melos coordinates commands, package scripts, and release workflows. | Shared resolution/lockfile reduces drift; workspace-wide changes need compatible constraints. Melos adds orchestration rather than another dependency resolver. | Use Pub to declare members and resolve; use Melos to run validated tasks across them. Avoid two divergent package-member lists or relying on Melos as the only dependency graph definition. |
| Shared helpers | Small `core_common` and narrow-purpose `core_utils`; no general-purpose third-party Result/Either dependency initially. | Dart sealed classes and typed exceptions can cover the starter's needs without another abstraction; teams may later need richer composition. | Add a library such as `fpdart` only if the product consistently uses functional composition and the team accepts the learning/API cost. |
| Analytics | Define a small event port and add a vendor adapter only after privacy/consent review. | Keeps features vendor-neutral and avoids shipping an unused SDK; analytics requires explicit data governance. | Do not emit credentials, identifiers not approved for collection, request/response bodies, or raw exception payloads. |

Stable release numbers change. Recheck package constraints against the selected Flutter SDK at the time of dependency changes; a Pub version being latest does not prove that the entire dependency graph is mutually resolvable.

## Pub Workspaces and Melos

- **Dart Pub Workspace** owns member declarations, shared package resolution, and the workspace lockfile. The root `pubspec.yaml` declares the workspace members; each non-root member opts into workspace resolution. Internal package dependencies use normal package constraints, not ad hoc path overrides.
- **Melos** discovers and orchestrates workspace tasks: bootstrap/validation as supported by the selected Melos release, analyze, tests, formatting, code generation, package scripts, and optionally coordinated versioning/changelog tasks.
- Keep Pub workspace membership as the source of truth. Configure Melos to operate on those members rather than maintaining a hand-copied list that can drift.
- With the recommended Melos 8 baseline, workspace settings live in the root `pubspec.yaml` under `melos:`; Pub workspace membership uses the `workspace:` key there as well. A separate `melos.yaml` is an older configuration convention and is not the recommended current setup.
- A workspace still has package-level `pubspec.yaml` constraints and public exports. A shared lockfile does not make one module's implementation a public API.
- Commit the generated root lockfile for the application workspace. Do not commit machine-local overrides or secrets.

**Trade-off:** Pub workspaces make local development and dependency selection consistent, but they couple package resolution. A workspace member must be compatible with the selected SDK and versions. If an independently released package needs a different SDK/dependency cadence, publish or maintain it outside the app workspace.

## Implemented workspace structure

```text
pubspec.yaml                    # root Flutter app + Pub workspace + Melos scripts
lib/
  main.dart                     # ProviderScope bootstrap
  src/
    app.dart                    # MaterialApp.router + shared theme
    navigation/
      app_router.dart           # app-owned GoRouter composition
test/
android/                         # existing platform host retained at root
ios/
packages/
  core/
    core_common/
    core_network/
    core_security/
    core_storage/
    core_database/
    core_design_system/
    core_theme/
    core_localization/
    core_utils/
    core_analytics/
  features/
    authentication/
      lib/src/{presentation,domain,data}/
      test/
    dashboard/
      lib/src/{presentation,domain,data}/
      test/
    profile/
      lib/src/{presentation,domain,data}/
      test/
    settings/
      lib/src/{presentation,domain,data}/
      test/
docs/
.github/
```

The host Flutter app remains at the repository root to preserve existing Android/iOS project paths and local developer setup. All 14 core/feature packages are Dart Pub Workspace members; Melos scripts include the root app for format/analyze and only packages with a `test/` directory for tests. The dashboard has a tested products API/cache slice; settings and profile still provide starter presentation entry points rather than complete features.

Each package gets a deliberate public `lib/<package>.dart` export; internals stay under `lib/src`. Put tests beside the package they validate. If a separate app directory becomes worth the platform-project migration cost, move the host into `apps/mobile` as a dedicated change and update commands, IDE settings, and CI together. If enforced internal layer isolation becomes important, split a feature into `*_domain`, `*_data`, and `*_presentation` packages; start with one package per feature to keep the starter understandable.

### Suggested internals

```text
lib/
  main.dart
  src/
    app.dart
    config/{app_environment,app_config}.dart       # add with environment implementation
    di/providers.dart                               # app composition as providers grow
    navigation/{app_router,route_refresh_notifier}.dart
    error/app_error_observer.dart
android/
  app/src/{development,qa,staging,production}/     # add when flavors are implemented
ios/
  Flutter/{Development,QA,Staging,Production}.xcconfig
  Runner.xcodeproj/xcshareddata/xcschemes/
packages/core/
  core_common/lib/src/{errors,result,clock}/
  core_network/lib/src/{client,interceptors,models,ports}/
  core_security/lib/src/{credentials,biometrics,platform}/
  core_storage/lib/src/{preferences,data_sources}/
  core_database/lib/src/{database,tables,daos,migrations}/
  core_design_system/lib/src/{buttons,fields,cards,feedback,dialogs}/
  core_theme/lib/src/{tokens,theme_data}/
  core_localization/lib/l10n/{app_en,app_hi}.arb
  core_utils/lib/src/{date,debounce,formatting}/
  core_analytics/lib/src/{events,adapters}/
packages/features/<feature>/lib/src/
  domain/{entities,failures,repositories,use_cases}/
  data/{models,data_sources,repositories,mappers}/
  presentation/{providers,state,pages,widgets,routes}/
packages/features/<feature>/test/{domain,data,presentation}/
```

These are ownership examples, not mandatory directories: create a folder only when it has real contents. Each package should have a public barrel (`lib/<package>.dart`) and keep implementation under `lib/src`. Avoid exposing generated DTOs, database rows, or internal route implementation through the barrel.

## Module responsibility matrix

| Module | Owns | Must not own |
|---|---|---|
| `core_common` | Minimal pure-Dart primitives: typed `Result`/failure shape only if consistently useful, shared error base types, clock abstraction if actually shared. | Feature entities, UI, platform plugins, general dumping-ground helpers. |
| `core_network` | Dio construction, base transport configuration, request/response codecs, API error mapping, cancellation, auth transport hooks. | Auth business rules, token persistence, UI state, feature DTOs, secrets in logs. |
| `core_security` | Ports/adapters for secure credential access and local device-auth capability/prompt; security-sensitive platform policy. | Server authorization, account business rules, ordinary app preferences, broad user/session state UI. |
| `core_storage` | Preference abstraction/adapter for small non-sensitive values. | Tokens, queryable caches, feature policy. |
| `core_database` | Drift database, schema, DAOs, migrations, cache primitives, test database builders. | Feature business decisions; feature repositories own cache policy. |
| `core_design_system` | Supported public widgets: buttons, fields, cards, progress/error/empty states, dialogs, bottom sheets, snackbar helpers. | Feature-specific screen flows or internal widget implementation imported by features. |
| `core_theme` | Color, typography, spacing, radius/elevation tokens; light/dark `ThemeData` and Material 3 composition. | Feature UI or duplicated design constants. |
| `core_localization` | ARB catalogs, generated localization API, locale metadata and formatting conventions. | Feature-specific hard-coded translation tables. |
| `core_utils` | Small, coherent pure helpers (date/number formatting if not in localization, debounce, parsing primitives). | Validators and generic extensions with no shared owner; do not let it become a catch-all. |
| `core_analytics` | Vendor-neutral event port and privacy-safe adapter boundary. | Raw request/response data, auth tokens, or unapproved identifiers. |
| `authentication` | Login/logout use cases, auth domain contracts, repository implementation, session state, auth screens and route contributions. | Global router construction or authorization decisions made only in client UI. |
| `dashboard` | Dashboard screen/widgets, tab shell contribution, dashboard-specific use cases/data. | Settings/profile internals or app-wide dependency registration. |
| `settings` | Theme/locale/biometric/notification preferences, app info, settings UI and logout intent. | Auth token handling or direct calls into unrelated feature internals. |
| `profile` | Profile domain, repository, data sources and screens. | Authentication implementation; consume an app-level identity contract if needed. |
| `app host (repository root)` | Entry point, provider composition root, global router, app-wide error observer, app shell and top-level lifecycle coordination. Environment selection is added with flavor implementation. | Feature repository implementation or feature business rules. |

Keep a module only when it has a stable cohesive responsibility, independent tests or a plausible reuse boundary. Do not create a package for every widget, DTO, or use case.

## Dependency rules

```mermaid
flowchart TB
  App["App host<br/>composition root"] --> FP["Feature presentation"]
  App --> Infra["Core infrastructure packages"]
  FP --> FD["Feature domain"]
  FData["Feature data"] --> FD
  FData --> Infra
  FD --> Pure["Dart SDK + narrow pure-Dart primitives"]
  Network["core_network"] --> Security["core_security ports"]
  Network --> Common["core_common"]
  Security --> Common
  Database["core_database"] --> Common
  Design["core_design_system"] --> Theme["core_theme"]
  Localization["core_localization"] --> FlutterSDK["Flutter localization + intl"]
```

Rules:

1. **Presentation -> domain; data -> domain.** Domain contains entities, repository contracts, and use cases. Presentation invokes use cases; it never imports data sources, Dio, Drift, or platform plugins.
2. **Data implements domain contracts.** Data sources speak HTTP/database/plugin types; repository implementations map DTOs/rows to domain types and map external failures to domain-safe failures.
3. **Domain points inward only.** Prefer Dart/Flutter-free domain packages and no imports from `data`, `presentation`, the app host, or other features. A minimal pure-Dart common primitive is allowed only if it does not smuggle feature policy across boundaries.
4. **App composes modules.** The app wires concrete providers and route contributions. Features expose small public APIs; do not export internal implementation classes.
5. **No feature-to-feature imports.** Share a truly generic contract in core, or coordinate through app-owned orchestration/events/navigation. Do not solve reuse by making a shared feature package.
6. **Infrastructure direction is acyclic.** `core_network` can consume a security-owned token source interface; `core_security` must not import network. Database/storage must not import feature packages.
7. **No reverse route dependencies.** Feature route contributions are passed into the app router or exposed through a narrow route API; feature screens do not import the app router.
8. **Enforce contracts in review and tests.** Dart packages enforce package-to-package edges; internal folders in a single feature package need import discipline. Add a dedicated import-rule tool only if violations become a recurring risk.

**Good:** `ProfilePage -> LoadProfile -> ProfileRepository -> ProfileRepositoryImpl -> ProfileApi (Dio)`.

**Bad:** `ProfilePage -> Dio`, `ProfileDomain -> Drift row`, `Settings -> AuthenticationRepositoryImpl`, or `core_security -> app router`.

## Clean Architecture responsibilities

| Element | Responsibility | Example |
|---|---|---|
| Entity/value object | Stable domain meaning and invariants; no JSON or UI annotations. | `UserId`, `Profile`, `SessionStatus`. |
| DTO/model | External wire shape or persisted row; may use serialization annotations. | `ProfileResponse`, `CachedProfileRow`. |
| Repository contract | Domain-facing operation and outcome, independent of transport/storage. | `ProfileRepository.loadProfile()`. |
| Data source | One external system boundary. | `ProfileApi`, `ProfileDao`, secure token adapter. |
| Repository implementation | Orchestrate sources, mapping, cache/network policy, and error translation. | `ProfileRepositoryImpl`. |
| Use case | One meaningful business/application action; compose only when it expresses a rule. | `RefreshSession`, `LoadProfile`. |
| Notifier/ViewModel | Translate UI intents to use cases; expose immutable `AsyncValue`/screen state. | `ProfileNotifier`. |
| Widget | Render state and emit intents; no persistence or HTTP. | `ProfileScreen`. |

Avoid adding an interface and use case for every one-line getter. Add a use case where it names a meaningful operation, coordinates policies, or gives independent tests. Simple read-only data can be exposed through a repository provider directly when that preserves clear ownership. Avoid generic `BaseRepository`, `BaseViewModel`, and universal CRUD abstractions that conceal feature behavior.

## Riverpod conventions

- Keep providers near their owner: feature `presentation/providers/` for UI-facing state; data package providers for repositories/sources; app composition at `lib/src/`.
- Use `Provider<T>` for injected dependencies, `FutureProvider`/`StreamProvider` for simple read-only async resources, `Notifier<T>` for synchronous mutable state, and `AsyncNotifier<T>` for async state transitions.
- Expose one immutable `UiState` per screen when screen state contains multiple coordinated fields. Use `AsyncValue<T>` for independent async loads rather than parallel nullable `data/error/isLoading` booleans.
- Prefer explicit constructor/provider dependencies. Use `ref.watch` for reactive dependency changes and `ref.read` in event handlers; do not read in `build` merely to bypass reactive updates.
- Keep providers scoped to lifecycle. Use `autoDispose` for transient feature flows; retain a provider only for a documented app/session lifetime.
- Invalidate only dependent data after mutations/logout. Avoid blanket invalidation that causes unrelated screens to refetch.
- Use `ProviderScope` overrides for fakes in unit/widget tests; no global singleton registry.
- Select the smallest state with `select` or split state by real ownership to reduce rebuilds. Do not fragment state into excessive providers without a measured need.
- Prefer native Riverpod 3 `Notifier`/`AsyncNotifier`. `StateNotifier` is a migration/compatibility option, not the default for new code.
- Riverpod generator is optional. Use annotations only if provider declarations/families justify the added generator; do not add code generation solely for novelty.

## Composition root and global errors

`main_<environment>.dart` selects a compile-time environment, then calls one `bootstrap(environment)` path. Bootstrap initializes Flutter bindings, loads validated config, initializes only required platform services, creates the root `ProviderScope` overrides, installs an app-level `ProviderObserver`, and starts the app. Avoid async platform initialization at import time.

The composition root is the only place that knows the concrete repository/source implementations and top-level feature routes. `ProviderObserver` and `FlutterError.onError`/`PlatformDispatcher.instance.onError` report redacted, typed diagnostics. They must not serialize state, request headers, tokens, bodies, or arbitrary `toString()` values. Expected failures are modeled and rendered; unexpected failures are reported without creating fake success states. Re-throw cancellation and never swallow errors.

## Design system and shared utilities

`core_theme` owns design tokens and light/dark Material 3 theme construction. `core_design_system` exports stable reusable widgets that consume tokens through public theme APIs. Features consume only those exports, not internal theme implementation files. Define accessibility semantics, focus/keyboard behavior, large text scaling, and contrast as part of component contracts.

Use built-in `intl` and `DateFormat`/`NumberFormat` for locale-aware display; do not create an app-global date parsing format. Parse external timestamps at the data boundary into unambiguous UTC instants, then render in the chosen user/device time zone. Currency symbols/precision come from locale and business configuration; never assume one currency.

Validation belongs with the feature/form unless multiple modules share the same exact rule. Debounce only user-driven high-frequency input and cancel timers/subscriptions on disposal. Prefer named extension libraries by domain and avoid broad `BuildContext` extensions. `core_utils` provides locale-aware date, time, and date-time formatting; initialize the supported Intl locale data at app startup. Dialog/confirmation/snackbar primitives belong in `core_design_system`; callers provide localized text, and domain-specific messages are mapped at the feature boundary.

## Dashboard, settings, and independent features

- Dashboard owns its screen content and tab-shell contribution. Use a GoRouter `StatefulShellRoute` with a separate navigator per persistent tab when users should retain each tab's back stack; use a single nested stack for simpler flows. Restore selected tab and route state only where the product's UX and privacy rules require it. Each dashboard route explicitly models loading, empty, error/retry, and success states.
- Settings depends on preference and use-case contracts, not individual feature internals. Theme mode and locale changes update app-level providers and persist non-sensitive values. The implemented preferences persist system/light/dark mode and English/Hindi; camera, location, and notification permission status and requests are handled by a platform adapter. Permission grants do not imply that the corresponding feature or notification delivery is implemented. Biometric preference is a user choice, but capability/enrollment must be rechecked at use time. Show the app version from build/package metadata and add a metadata plugin only if runtime lookup is needed. Logout is an auth intent exposed through an app-level contract.
- Profile consumes app-owned identity/session contracts or a profile repository. It must not depend on the authentication feature's private data implementation.
- Each feature exposes routes/screens through a small public API. The app maps route names, deep links, auth protection, and shell placement centrally. Feature-specific pages own loading, empty, error, and success states.

## Centralized navigation with GoRouter

```mermaid
flowchart TD
  Link["OS / web deep link"] --> Router["App-owned GoRouter"]
  Router --> Redirect["Auth/session redirect policy"]
  Redirect --> Public["Public routes<br/>sign-in, recovery"]
  Redirect --> Shell["Protected dashboard shell"]
  Shell --> Tabs["Stateful shell branches"]
  Tabs --> Home["Dashboard branch"]
  Tabs --> Profile["Profile branch"]
  Tabs --> Settings["Settings branch"]
  Shell --> Detail["Nested feature detail route"]
  Expired["Session invalidated"] --> Redirect
```

- The application creates one router in the app composition layer. Its redirect policy reads only safe auth status (`unknown`, `unauthenticated`, `authenticated`, `expired`) and does not access token values.
- While startup session restoration is `unknown`, show a bootstrap/loading route rather than redirecting to login and then back. Redirect only after the state is resolved.
- Public auth routes and protected routes are centrally declared. On logout/expiration, clear protected provider state and replace the stack with a sign-in route; never leave protected screens reachable by popping history.
- Use `StatefulShellRoute` branches for persistent bottom-navigation tabs when preserving each tab's nested stack is desired. The app shell owns selection and route branch configuration; feature modules contribute route definitions, not an independently built bottom bar/router.
- Use stable named paths for deep links, validate/parse path parameters at the route boundary, and never put tokens, secrets, or sensitive account data into the URL. Restore route/tab state only after session policy and privacy implications are reviewed.
- If an unauthenticated deep link points to a protected page, preserve only a validated internal destination for post-login navigation. Reject external/open redirects and avoid copying sensitive query parameters into auth routes.
- Avoid rebuilding a new GoRouter on each auth-state change. Use a stable router and a small refresh bridge/listenable to trigger redirects. Test redirect loops, cold start, expired session, logout, and nested back behavior.

Navigation details, environment variants, persistence, security, and test gates are covered in the linked companion documents.
