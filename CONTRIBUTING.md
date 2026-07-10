# Contributing

1. Install XcodeGen and run `./scripts/install-hooks.sh`.
2. Create a focused branch from `main`.
3. Keep domain behavior in `LocalRead/Core` when it does not depend on UI or audio frameworks.
4. Add or update tests for queue, progress, and persistence changes.
5. Run `./scripts/verify.sh` before opening a pull request.

Do not commit reading content, credentials, signing identities, or generated build products. Keep the app usable without an account or paid service.
