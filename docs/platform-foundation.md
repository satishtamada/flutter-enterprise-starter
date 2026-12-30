# Platform foundation

## Environment and flavor strategy

Use four explicit environments: development, QA, staging, and production. Keep one typed immutable `AppEnvironment` and validate it once during bootstrap. Environment config contains non-secret values such as API base URL, app display name/suffix, log policy, and service configuration identifiers.

### Ownership

- **Dart bootstrap:** environment entry point, strongly typed config, fail-closed validation, feature flags that are safe to ship, and environment-specific provider overrides.
- **Android:** product flavors with distinct `applicationIdSuffix`, app label, icons, and flavor-specific Firebase `google-services.json` only if Firebase is actually used.
- **iOS:** matching schemes/configurations with bundle identifier, display name, icons, and flavor-specific `GoogleService-Info.plist` only if needed. Build phase scripts must select a config matching the scheme.
- **Backend:** environment endpoints and credentials; the client may identify a target but cannot make a bundled value secret.

### Accidental production inclusion safeguards

1. Make the production entry point select only production configuration; validate that its app identifier and allowed hosts match a production allowlist. On mismatch, fail startup/build rather than falling back.
2. Do not use a permissive default for missing environment fields. A build must state its intended environment.
3. Keep production and non-production identifiers, signing credentials, Firebase app registrations, and CI deployment secrets separate.
4. Add a CI check that builds each flavor with its intended entry point/config and inspects application ID, URL allowlist, display label, and bundled service file. A successful compile alone does not prove correct targeting.
5. Restrict debug logs and mock/test endpoints to non-production builds. Add a startup/build assertion that fails if a production define is paired with debug/test config.
6. Do not embed API keys/secrets in Dart defines; build arguments are visible in artifacts and logs. Keep signing credentials in protected CI secrets and out of the repository.

Example command shape once flavors are wired:

```sh
flutter run --flavor development -t lib/main_development.dart \
  --dart-define=APP_ENV=development
flutter build appbundle --flavor production -t lib/main_production.dart \
  --dart-define=APP_ENV=production
flutter build ipa --flavor production -t lib/main_production.dart \
  --dart-define=APP_ENV=production
```

These are target commands; this blueprint does not add actual Android product flavors, Xcode schemes, Firebase config, icons, or signing settings. Validate exact command flags against the generated platform project and current Flutter tooling when implementing.

## Local persistence

### Recommendation: Drift/SQLite

Drift is the default for an enterprise starter because relational data, constraints, joins, transactions, deterministic migrations, and SQL-level testability suit normalized offline caches. Isar is a reasonable alternative for document/object-oriented local workloads with simple object queries and reactive access. Do not select based on a benchmark alone; model real access patterns and verify current platform support, maintenance, migration strategy, and licensing before adoption.

| Data | Storage | Notes |
|---|---|---|
| Refresh credential or equivalent secret | `core_security` secure storage | Small secret only; OS-backed protection; handle deletion, rotation, backup, and device-change semantics. |
| Access token | Process memory only | Short-lived; never app state, logs, route arguments, preferences, or database. |
| Theme, selected locale, non-sensitive UX preferences | `core_storage` using `shared_preferences` | Small scalar/key-value values only; not a transactional or authoritative store. |
| Offline cache, normalized domain data, sync metadata | `core_database` using Drift | Repository owns cache policy and maps rows to domain models. Apply TTL/eviction and logout cleanup by data classification. |
| Large files/media | Filesystem/cache layer with explicit protection/retention | Store references/metadata in DB; do not assume private app storage is encrypted against a compromised device. |

### Database rules

- Open and configure the database through an app-lifetime provider/repository at bootstrap, off the UI critical path where work is heavy. Close it during controlled app teardown/tests.
- Use an integer schema version and explicit ordered migrations. Each migration must preserve valid user data or deliberately invalidate a documented cache. Test upgrades from every supported prior schema, not just a fresh database.
- Define DAOs around cohesive tables/queries. Features depend on repository contracts, never Drift's `DataClass`, generated `Companion`, or raw SQL.
- Keep cache freshness/source-of-truth metadata. Define TTL, stale-while-revalidate behavior, offline reads, and conflict strategy per feature; do not assume cached server data stays authorized forever.
- Run SQLite/in-memory or temporary-file database tests for constraints, transaction rollback, mapping, migrations, and cache expiration. Avoid tests that share a global database.
- On logout/identity change, delete session-scoped data and invalidate providers. Retain only explicitly user-owned data allowed by product policy.
- SQLite is not encrypted by default. If sensitive data must be cached, classify it first, minimize retention, and evaluate SQLCipher/platform encryption and key handling. Keep any DB encryption key in secure storage and plan key loss/rotation; do not invent a software-only key embedded in the app.
- Secure storage and a local DB do not make a rooted/jailbroken device trustworthy. Backend access remains authoritative.

### Drift versus Isar trade-off

Use Drift when the app needs relational queries, transactional updates, schema migrations, an inspectable SQL model, or a robust offline cache. Its downsides are SQL/schema discipline, generated DAO setup, and more explicit migration work. Use Isar for object-centric collections and reactive document access where relation-heavy querying is not a requirement; its downsides include lock-in to a different data model and migration/tooling considerations. Add neither as a universal abstraction: keep the chosen DB behind repository/data-source boundaries.

## Theme and design-system contract

`core_theme` defines semantic color roles, typography scale, spacing, radius, elevation, motion, and light/dark `ThemeData` using Material 3. Use semantic names (`surface`, `onSurface`, `danger`) instead of raw colors in features. Theme mode is `system`, `light`, or `dark` and persisted as a non-sensitive preference.

`core_design_system` exposes versioned public widgets:

- Primary/secondary/destructive buttons and progress indicators.
- Text fields with accessible labels, validation semantics, focus handling, and obscured input.
- Cards, loading states, error states with retry affordance, and empty states.
- Confirmation dialogs, custom dialogs, modal bottom sheets, and snackbars.

Feature screens compose these public controls and can add feature-specific widgets locally. Define keyboard/focus behavior, screen-reader semantics, minimum touch target, contrast, text scaling, and responsive layout as design-system acceptance criteria. Do not expose internal token implementation details as a feature API. Avoid a design-system package dependency on feature packages.

## Localization

- Use Flutter's generated localization pipeline: set `flutter: generate: true`, configure `l10n.yaml`, store source translations in `packages/core/core_localization/lib/l10n/`, and expose the generated localization class through a small public package API. English (`app_en.arb`) and Hindi (`app_hi.arb`) are currently supported.
- App shell installs generated `localizationsDelegates`, supported locales, and locale resolution. Feature user-visible text is represented by generated keys, not hard-coded literals or hand-built maps.
- Persist the user's English/Hindi selection in preferences. The current Settings selector defaults to English; runtime updates flow through an app-level provider and rebuild `MaterialApp.router`.
- Use `intl` for locale-aware dates/numbers/currency. Store instants in UTC or an explicit zoned representation; format for the selected locale/time zone at presentation. Never parse ambiguous dates using the current locale implicitly.
- Use logical layout directions (`start`/`end`) and framework text direction. Telugu and Hindi are LTR, but test an RTL locale before claiming RTL readiness. Keep layout mirroring, icons, and text alignment correct for RTL.
- Keep ARB keys stable and include translator context/descriptions for ambiguous phrases. Treat missing translations as CI failures or an explicit reviewed fallback; do not silently hide missing text.
- Generation command: run `flutter gen-l10n` from `packages/core/core_localization`; package-wide CI runs generation/analyzer and checks generated output is current without hand-editing generated Dart.

When a translation changes, update every supported locale or deliberately define and test the fallback. Do not put feature-specific policy in `core_localization`.

## Date, number, and utility boundaries

- Format dates, time zones, currencies, and numbers with locale-aware APIs; do not hardcode separators, timezone offsets, or currency symbols.
- Keep domain timestamps explicit (`DateTime` UTC instants or a domain type that preserves a zone/offset); parse API representation in data mapping.
- `core_utils` is limited to small broadly useful pure helpers. Feature input validation stays with the feature; domain invariants stay in domain; dialogs stay in design system; locale formatting stays in localization.
- Use typed failures and a central mapping from known domain/network errors to user-safe localized messages. Never display raw server messages or exception stacks as user-facing copy.
