---
name: contribute-appsflyer-defold
description: Contribute changes to the AppsFlyer for Defold fork, including Lua client behavior, native bindings, SDK version updates and upstream fixes.
---

# Contribute to AppsFlyer for Defold

Start in the fork checkout. Inspect the current branch and remotes. Kelev's layer in `appsflyer/client.lua` owns the game's measurement gate. The native extension under `extension-appsflyer/` derives from AGulev's bridge. Isolate a generally applicable native fix in its own commit when practical so it can be proposed upstream independently.

- For a Lua behavior change, exercise `tests/client.lua` from the root. Preserve the return contract on unsupported platforms and keep the client usable from a single owning script.
- For a binding change, trace the registration and argument validation in `src/appsflyer.cpp` under the extension, then the iOS implementation and the Android JNI and Java implementations. SDK operations run on the native UI thread. Asynchronous results go through the callback queue to Defold's Lua update thread. Preserve callback replacement, teardown and foreground-session readiness.
- For public API changes, update the editor contract in `extension-appsflyer/api/appsflyer.script_api`, the manual in `docs/index.md`, and the affected sample or smoke assertions. For a dependency upgrade, check the official artifacts and migration notes for both platforms, update the Android Gradle and iOS Podfile pins, and reconcile the expected version in `tests/smoke.script`.
- Build the affected targets with the pinned workflow in `.github/workflows/bob.yml`. Use `tests/README.md` for runtime cases that reproduce the change. For library packaging changes, import the resulting ZIP into a separate consumer and build it there.
- Preserve the Apache license, upstream attribution and modification notices. Include the affected platforms, tests run and remaining verification gaps in the contribution. Use `README.md#verification` for new evidence and `docs/sdk7-upgrade.md` for historical context.
