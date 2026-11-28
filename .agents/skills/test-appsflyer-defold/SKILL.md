---
name: test-appsflyer-defold
description: Validate or troubleshoot AppsFlyer for Defold with Lua tests, native smoke builds, registered-app delivery callbacks and deep-link scenarios.
---

# Test AppsFlyer for Defold

Use an SDK checkout matching the revision under test. Run the commands below from its root. Select checks that answer the question being investigated. The [test guide](https://github.com/kelev-games/appsflyer-defold/blob/main/tests/README.md) gives the platform commands, signing steps and expected markers. Prefer the checkout's copy for older revisions.

| Question | Check and observable result |
| --- | --- |
| Does the measurement client gate events? | Run `lua tests/client.lua` using the Lua version in `.github/workflows/bob.yml`. This exercises the client against a stubbed bridge. |
| Does the extension load on the target? | Build with the Bob and Java versions pinned in CI. Select `/tests/smoke.collectionc` via a nonsecret external settings override and launch with the Dev Key blank. Check the SDK version, `NEW_API_VALIDATION_PASS` and `MISSING_KEY_PASS`. |
| Does the client deliver an event? | For an authorized registered app, use the default sample with `sample.measurement = 1`. Require a session-start callback and event success for `defold_sdk_smoke`. Record any failure callback even if a success follows. Use the full smoke collection for stop/resume, callback replacement and UID checks. |
| Did a deep link reach Lua? | Use `/tests/deeplink.collectionc` with the test scheme. Give each cold, background and foreground launch a different token and compare each sent token with its callback. HTTPS OneLink and deferred-install attribution need their own configured scenarios. |

Bob mounts the parent of each settings override. Put the nonsecret override alone in a directory outside the checkout and keep build output elsewhere. For live delivery, confirm the target app, device and test traffic are in scope. Use the target's secret source and `tests/inject_credentials.py` after the native build. Sign the resulting local copy. An isolated emulator or simulator avoids replacing an existing game with the same package ID.

For iOS session errors, capture callback kind, code, order and counts across fresh install, relaunch and explicit stop/resume. A successful event can coexist with a duplicate session-start failure. Keep debug logs private and report sanitized markers. Distinguish native acknowledgment from dashboard observation, and identify the device or simulator used.
