# Security Policy

## Reporting a vulnerability

Please do not report exploitable vulnerabilities in a public issue. Use GitHub's **Private vulnerability reporting** or a private Security Advisory for this repository. If that feature is not enabled, contact a repository maintainer privately using the contact published in the repository profile and include only the minimum details needed to reproduce the issue.

The repository currently has no published maintainer security contact. Maintainers must enable private reporting or publish a monitored contact before public release. Do not send secrets, real user data, or production tokens with a report.

Include the affected commit/version, impact, prerequisites, and a safe reproduction outline. Allow maintainers time to assess and coordinate a fix before public disclosure.

## Scope and support

This repository is currently a documentation blueprint and Flutter scaffold. No production service, backend, or authenticated deployment is provided. Security assumptions and implementation guidance are in [docs/security-and-auth.md](docs/security-and-auth.md); they are not a guarantee of application security.

Only supported, current releases should be considered for security fixes once release branches are established. That support policy is not yet defined.

## Secret handling

Never commit API keys, passwords, signing keys, keystores, service-account credentials, tokens, local properties, or production configuration. If a secret is committed, treat it as compromised: revoke/rotate it at its issuer, remove access as needed, and coordinate history cleanup with maintainers. Deleting the file in a later commit does not revoke the secret.
