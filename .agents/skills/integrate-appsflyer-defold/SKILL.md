---
name: integrate-appsflyer-defold
description: Integrate the Kelev Games AppsFlyer SDK in a consuming Defold game, including measurement preferences, attribution callbacks and in-app events.
---

# Integrate AppsFlyer in a Defold game

1. Inspect the game's `game.project`, existing attribution extensions, supported platforms and saved measurement preference. Choose a compatible version from the fork’s [releases](https://github.com/kelev-games/appsflyer-defold/releases) and pin the versioned download URL for its `appsflyer-defold.zip` asset in Project → Dependencies. An existing extension may already register the global `appsflyer` module. Resolve ownership before adding a second copy. Use the README and sample at the game's chosen revision. [Installation and Lua example](https://github.com/kelev-games/appsflyer-defold#install)
2. Match the Android package or iOS bundle identifier to its registered AppsFlyer app. iOS also needs the numeric App Store ID without the `id` prefix. Keep the client Dev Key out of Extender uploads. For test bundles, use the local injection and signing procedure in the [device test guide](https://github.com/kelev-games/appsflyer-defold/blob/main/tests/README.md).
3. Give one long-lived script ownership of `require "appsflyer.client"`. Route calls from other Lua states to it with messages. Guard direct native calls with `client.is_supported()`, register the single callback, and set any applicable customer ID and consent signals before enabling measurement. Restore the game's saved preference at launch and call `client.set_enabled(boolean)` when it changes. Clear the callback in the owner's `final`.
4. Submit events through `client.log_event(name, values)`. Use flat string keys and string or numeric values. Numbers reach the native SDK as strings. Handle the returned status for local submission and the named native callbacks for asynchronous outcomes. For deep links, handle `DEEP_LINK_RESULT` and route only destinations the game supports. [Native API and payloads](https://github.com/kelev-games/appsflyer-defold/blob/main/docs/index.md)
5. Build through the game's own entry point. Exercise disabled measurement, the enabled path on an intended mobile target, and any desktop or HTML5 fallback the game ships. Identify which checks used real credentials when reporting results.
