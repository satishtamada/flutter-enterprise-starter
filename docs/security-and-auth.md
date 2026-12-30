# Authentication, biometrics, and security

This is a client architecture, not a substitute for backend authentication, authorization, transport security, device policy, or a product-specific threat model. The server is authoritative for account state, token validity, and access control.

## Current runnable example

The authentication package currently demonstrates `POST https://dummyjson.com/auth/login` with `expiresInMins: 30`, startup session restoration through `/auth/refresh` and `/auth/me`, and sign-out. It retains the access token only in repository memory and writes the refresh token with `flutter_secure_storage`; UI/provider state contains only profile fields. The Profile feature receives display values from the app composition root and has no authentication-package dependency. The demo uses a hard-coded public sample API base URL, does not persist cookies, and must not be treated as a production backend integration.

This is the initial vertical slice, not the complete lifecycle specified below: automatic 401 retry/single-flight refresh, remote revocation, protected-route redirects, session timeout, biometric gating, secure-storage failure recovery, and session-scoped cache cleanup remain to be implemented for a real backend. Do not send sensitive production credentials to the public demo service.

## Authentication components and ownership

- **Authentication domain:** `Login`, `Logout`, `RestoreSession`, `RefreshSession`, and domain repository contracts. Keep access/refresh token strings out of entities and state exposed to presentation.
- **Authentication data:** login/refresh API adapter, repository implementation, DTO mapping, session policy coordination. It depends on `core_network` and `core_security`; the domain does not.
- **`core_security`:** secure-token-store interface/adapter, local device-auth adapter, and OS-specific security integration. It does not decide server authorization.
- **`core_network`:** API Dio client, a narrow `AccessTokenSource` port, authorization header behavior, transport error mapping, and the refresh coordination hook. The auth implementation is injected into the port; the network module does not import the authentication feature.
- **Application composition:** wires providers and global route/session behavior. Authentication screens see safe session state and operation outcomes, never token values.

Use separate Dio instances for normal API traffic and auth/refresh calls. The refresh client has no auth-refresh interceptor, so a failed refresh cannot recursively refresh itself. Exclude unauthenticated endpoints explicitly; do not infer auth requirements from fragile URL string matching.

## Authentication and session lifecycle

```mermaid
sequenceDiagram
  participant App as App bootstrap
  participant Auth as Auth repository/use cases
  participant Secure as Secure token store
  participant API as Auth/API service
  participant UI as Router/UI
  App->>Auth: RestoreSession
  Auth->>Secure: Read refresh credential
  alt no credential
    Auth-->>UI: unauthenticated
    UI->>UI: show sign-in route
  else credential exists
    Auth->>API: validate session or refresh per backend contract
    alt valid
      API-->>Auth: access token + optional rotated refresh token
      Auth->>Secure: atomically persist rotated credential
      Auth-->>UI: authenticated (safe session state only)
    else invalid/revoked/expired refresh
      Auth->>Secure: delete credentials
      Auth-->>UI: session expired
      UI->>UI: clear protected state and route to sign-in
    else transient network failure
      Auth-->>UI: restoration unavailable (not authenticated success)
      UI->>UI: show retry/offline policy; do not silently discard credential
    end
  end
  UI->>Auth: Login(credentials)
  Auth->>API: authenticate over TLS
  API-->>Auth: short-lived access + refresh credential
  Auth->>Secure: persist refresh credential
  Auth->>Auth: retain access token in memory only
  Auth-->>UI: authenticated (tokens excluded)
  UI->>Auth: Logout
  Auth->>API: best-effort revoke if supported
  Auth->>Secure: clear locally regardless of revoke outcome
  Auth->>Auth: invalidate session-bound providers and caches
  Auth-->>UI: unauthenticated
  UI->>UI: replace protected navigation with sign-in
```

### Lifecycle rules

1. Login sends credentials only over validated TLS to the configured auth endpoint. Do not retain passwords or echo credential fields in errors.
2. Keep the access token in a private in-memory credential coordinator for the current process. The refresh credential belongs in OS-backed secure storage. Do not expose either as `StateFlow`, `AsyncValue`, widget state, provider debug output, route arguments, preferences, database rows, or analytics.
3. If the backend rotates refresh tokens, persist the replacement securely before reporting refresh success or replaying waiting requests. Store token pairs as one versioned record where the storage API permits; account for interrupted rotation and server revocation semantics.
4. On app restart, restore from the refresh credential and follow the backend contract: session validation endpoint or refresh exchange. Do not trust a locally decoded JWT expiry as proof of validity. Apply a small clock-skew margin only to client scheduling; the server decides validity.
5. On explicit logout, clear local credentials and sensitive/session-scoped caches even if server revocation is offline. Report the remote revocation failure through a redacted diagnostic channel, not by keeping the user locally signed in.
6. On permanent refresh failure (`invalid_grant`, revoked token, or backend-defined terminal response), clear credentials, invalidate session providers, remove protected cached data per retention policy, and transition once to expired/unauthenticated.
7. On transient refresh failure (timeout, DNS, server unavailable), preserve credentials, surface an unavailable/retry state, and do not claim authentication succeeded or force destructive logout without policy.
8. Treat HTTP `401` as an authentication signal only where the API contract says so. A `403` normally means authenticated but not allowed and must not trigger token refresh.
9. Enforce idle/session lock timeout in the client as a UX/privacy control, but enforce absolute expiration and authorization on the server.

## Coordinated token refresh (single-flight)

```mermaid
sequenceDiagram
  participant R1 as Request A
  participant R2 as Request B
  participant I as Auth interceptor
  participant C as Token refresh coordinator
  participant S as Secure token store
  participant T as Refresh endpoint (bare Dio)
  R1->>I: 401 with token generation N
  R2->>I: 401 with token generation N
  I->>C: refreshIfCurrent(N)
  I->>C: refreshIfCurrent(N)
  Note over C: One in-flight Future per session generation
  C->>S: read refresh credential
  C->>T: one refresh request
  T-->>C: new access + rotated refresh
  C->>S: securely persist rotation
  C-->>I: new access token
  I-->>R1: replay once with generation N+1
  I-->>R2: replay once with generation N+1
```

Implementation contract:

- The coordinator stores one shared in-flight refresh `Future` for the current session/generation. Concurrent 401 handlers await that same future; they never each call the refresh endpoint.
- If a request used generation `N` but a different request already advanced to `N+1`, retry once with the current token rather than refreshing again.
- Mark the original request as replayed and permit at most one replay. A second 401 is terminal for that request and follows the session failure policy.
- Refresh with a dedicated bare Dio instance, finite connect/receive/send timeouts, cancellation handling, and no refresh interceptor.
- Do not replay non-idempotent or non-rewindable request bodies unless the backend supports an idempotency key and the request can be safely reconstructed. Keep retry safety explicit.
- Distinguish invalid refresh credentials from transient transport failure. A `finally` path must release the shared future/lock; cancellation must not leave the coordinator permanently stuck.
- Serialize token-store writes and session invalidation. If logout races with refresh, use a session generation/epoch so a stale refresh cannot resurrect a logged-out session.
- Avoid logging headers, request options, bodies, response bodies, or raw exception objects. Redact URLs if query parameters may contain sensitive values.

An interceptor's queueing feature alone is not the design: requests can already be in flight, and serializing every response can harm throughput. The explicit shared future plus generation check prevents multiple refresh calls while allowing independent normal requests.

## Biometric and device credential flow

Biometrics are local user-presence verification for unlocking an app-protected session. They are **not** server authentication, a login credential, or an authorization decision.

1. After server login, offer opt-in only after the user understands what it enables. Store the opt-in flag as a non-sensitive preference.
2. At unlock, check whether device authentication is supported and enrolled, then show the platform prompt. Use plugin APIs to distinguish unavailable, not enrolled, lockout, cancellation, and failure.
3. On success, allow the secure-storage operation or unlock the app's local session according to the platform's configured access control. Retrieve the refresh credential from secure storage only after that policy permits it; never derive a token from biometric data.
4. Re-authenticate with the server when a credential refresh or protected operation requires it. Backend scopes and authorization still apply.
5. On opt-out, app logout, permanent token invalidation, or device-auth key invalidation, remove the opt-in marker and relevant protected credential/cache according to the session policy.
6. Offer device passcode/PIN fallback only when the product's risk policy permits it and the OS prompt explicitly supports it. A custom app PIN is not equivalent to the device credential.

**Android:** use supported `BiometricPrompt`/device credential mechanisms through the plugin/native layer; declare only needed permissions, configure `MainActivity`/embedding requirements per plugin docs, handle biometric enrollment changes and lockout, and use Android Keystore-backed cryptographic protection where required. Do not treat app-level booleans as proof of biometric enrollment.

**iOS:** configure the required Face ID usage description, use Keychain access-control policy appropriate to the desired passcode/biometric fallback, and account for biometric enrollment/key invalidation. Touch ID/Face ID availability and prompt policy are controlled by iOS; do not collect biometric templates.

The `local_auth` prompt and secure-storage plugin options do not automatically prove that a particular key is cryptographically gated by biometric presence. If the requirement is “this credential can only be read after biometric/device authentication,” verify the exact plugin/platform implementation or provide a reviewed native Keychain/Keystore adapter and test it on physical devices.

## Security architecture and limitations

### Flutter/client controls

- Typed configuration validation and no production fallback to development endpoints.
- TLS-only Dio configuration, finite timeouts, safe error mapping, request cancellation, and redacted logging.
- Secure storage for small credentials; minimize in-memory lifetime and never serialize secrets.
- Route guarding and local session state for UX; backend still validates every protected request.
- Optional certificate pinning through a reviewed networking/native implementation, with key rotation and backup-pin/recovery procedures.
- Release obfuscation and symbol retention; dependency and source scanning in CI.
- Android screenshot blocking on selected sensitive screens via native `FLAG_SECURE` integration; provide a narrowly scoped wrapper and test it.
- Mask sensitive input, avoid autofill/clipboard for secrets where appropriate, and clear sensitive temporary UI state.

### Native/platform controls required

- Android: backup/data extraction exclusions for credential-related app files, Network Security Config (no cleartext in release), signing config and Keystore policies, permissions, optional screenshot flags, and biometric/Keystore access-control behavior.
- iOS: App Transport Security, Keychain access class/access groups, Face ID usage text, entitlements, signing/provisioning, and optional screen-capture response policy.
- Both platforms: verify actual plugin versions and platform defaults. Keep platform changes reviewed and tested on supported OS versions.

### Backend controls required

- Credential verification, token issuance/rotation/revocation, expiry, account/session limits, authorization on every operation, abuse throttling, and anomaly detection.
- TLS endpoint security and certificate lifecycle; trust validation cannot be replaced by client pinning.
- Server-side enforcement for data access, business policy, and session invalidation. Client route guards are not access control.

### Threat controls that are not guarantees

- **Certificate pinning:** may reduce some interception risks but can cause outages during certificate rotation and cannot secure a compromised app/device. Use only with a tested backup pin and release recovery plan; validate whether platform trust plus TLS already meets the threat model.
- **Root/jailbreak detection:** best-effort signals, bypassable by a determined attacker, and prone to false positives. Do not rely on it as the sole gate or claim it makes the app secure. Use only for risk-based telemetry/server policy.
- **Obfuscation:** raises reverse-engineering cost but does not hide secrets embedded in the binary or replace server-side controls. Store mapping/symbol files securely for crash deobfuscation and restrict access.
- **Screenshot blocking:** Android can block some screenshots/recording in selected windows; iOS does not provide equivalent universal prevention. Respond to capture state where useful, but do not claim screenshots are impossible.
- **Sensitive logging:** disable verbose logs in release, redact by construction, and test that secrets never appear in logs, crash reports, or analytics. Do not rely only on a log-level toggle.
- **Clipboard:** avoid copying secrets; if a flow requires clipboard use, communicate risk and clear it where platform APIs permit. Clipboard clearing is not guaranteed.

Never put API keys, signing keys, passwords, production credentials, or service-account secrets in Dart source, `--dart-define`, git history, Firebase config, or CI logs. Mobile client configuration is inspectable; secrets requiring confidentiality belong on a server.
