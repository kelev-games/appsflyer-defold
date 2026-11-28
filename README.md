# AppsFlyer for Defold

A community library for install attribution, OneLink results, and in-app events on Android and iOS. The native code comes from the [Defold AppsFlyer extension](https://github.com/AGulev/defold-extension-appsflyer/tree/b9ea86562e29e7a38746b65bb011f77170a95bf5). This project pins AppsFlyer 7.0.4 on both platforms and adds a Lua client for games with a measurement preference. See [NOTICE](NOTICE) for provenance.

## Install

Use Defold 1.14.1 or later. Add `https://github.com/kelev-games/appsflyer-defold/archive/<commit-sha>.zip` to **Project → Dependencies**, substitute the full Git commit you want to use, then select **Fetch Libraries**. To package the library from a checkout:

```sh
mkdir -p dist
git archive --format=zip --prefix=appsflyer-defold/ -o dist/appsflyer-defold.zip HEAD -- game.project appsflyer extension-appsflyer LICENSE NOTICE
```

Serve the ZIP over HTTP, add its URL under **Project → Dependencies**, and select **Fetch Libraries**. Both the Lua module and native bridge are included. For a repeatable build use an immutable URL for each revision. Android requires API 21 or later.

## Game integration

The game supplies its registered AppsFlyer dev key in `appsflyer.key` and its numeric App Store ID in `appsflyer.apple_app_id` on iOS. Keep the dev key out of settings uploaded to Extender. The [device test guide](tests/README.md) shows how to inject it locally into an unsigned bundle before signing. The dev key ships in the mobile client. Keep account API tokens on your server. Configured builds initialize the native SDK at startup. The Lua client starts sessions only after your game enables measurement.

Use a single long-lived Defold script to register the native callback and own the measurement preference. Send preference changes and game events to that script from other Lua states. Restore your saved preference on every launch. The sample starts disabled.

```lua
local client = require "appsflyer.client"

function init(self)
    if client.is_supported() then
        appsflyer.set_callback(function(self, kind, data)
            if kind == appsflyer.DEEP_LINK_RESULT and data.status == "FOUND" then
                -- Handle the game's supported deep-link values here.
            elseif kind == appsflyer.EVENT_FAIL then
                print("AppsFlyer event failed", data.event_name, data.code)
            end
        end)
    end
end

function on_message(self, id, message)
    if id == hash("measurement_changed") then
        local ok, reason = client.set_enabled(message.enabled)
        if not ok then print("Measurement unavailable", reason) end
    elseif id == hash("level_completed") then
        client.log_event("af_level_achieved", { af_level = message.level })
    end
end

function final(self)
    if client.is_supported() then appsflyer.set_callback(nil) end
end
```

Disabling measurement stops the native SDK and rejects subsequent events. Re-enabling resumes the SDK. `log_event` returns true when submitted to the bridge. The callback reports delivery or failure. On desktop and HTML5 the client returns `false, "unsupported_platform"`. Event values support flat string keys and string or number values. The bridge sends numbers as strings.

Set customer ID and any applicable consent signals before enabling measurement. The native API also exposes TCF, anonymization, currency, and partner sharing controls. Configure URL schemes or associated domains for the links your game supports. The [editor API reference](extension-appsflyer/api/appsflyer.script_api) describes each function and callback.

## Run the sample

Open `game.project` in Defold or use Bob 1.14.1 with Java 25. Run the Lua client tests with `lua tests/client.lua` using Lua 5.1.5. To build the Android sample:

```sh
java -jar "$BOB_JAR" --platform arm64-android --architectures arm64-android --archive --bundle-format apk --bundle-output dist/android resolve build bundle
```

For iOS use `arm64-ios` or `arm64_sim-ios` for both platform arguments, omit `--bundle-format apk`, and choose a separate output directory. The default sample prints the native SDK version without requesting a session.

For a delivery test, use your registered test app's package or bundle ID and local credential injection as described in the device test guide. Set `[sample]` → `measurement = 1` in the nonsecret sample settings. Launch on a test device. The sample sends `defold_sdk_smoke` after a successful session and prints the event name on delivery. Verify the install and event in that app's AppsFlyer dashboard.

## Verification

| Check | Result |
| --- | --- |
| Build and install | Defold 1.14.1 built Android arm64, iOS arm64 device and simulator bundles, and HTML5. A separate project imported the packaged library. |
| Lua contract | Lua 5.1.5 tests passed for enabling, disabling, repeat calls, missing configuration and unsupported platforms. |
| Native input validation | A Pixel 8 and an iPhone 17 Pro simulator reported SDK 7.0.4 and passed the bridge's input-validation and missing-key smoke checks. |
| Registered-app delivery | An Android arm64 emulator and an iPhone 17 Pro simulator received native success callbacks for a session and the named `defold_sdk_smoke` event. An earlier iOS bridge attempted two session starts on initial enable and received `START_FAIL` code 10. After correcting the redundant resume, fresh install and relaunch each produced one session start and a successful event. A subsequent explicit stop/resume produced one further successful session. |

These checks used Temurin 25.0.4.1+1 and Bob revision `ee283d4dad9fa451dd6399d83602e1dc25133681`. Dashboard ingestion, campaign attribution, OneLink and deferred deep links, ATT/IDFA and SKAN remain unverified for this fork. The [native API manual](docs/index.md) documents supported calls and limitations, including flat event parameters and the absence of receipt validation and dedicated ad-revenue reporting.

## Agent skills

Agents working in this checkout can use the skills listed in [AGENTS.md](AGENTS.md). To use a skill in a game repository, copy its directory from [the skills folder](.agents/skills/) into the game's `.agents/skills/`. In Codex, invoke the skill by name, for example `$integrate-appsflyer-defold`.

| Skill | Use it for |
| --- | --- |
| [integrate-appsflyer-defold](.agents/skills/integrate-appsflyer-defold/SKILL.md) | Adding the SDK to a game and connecting consent, callbacks and events |
| [test-appsflyer-defold](.agents/skills/test-appsflyer-defold/SKILL.md) | Running Lua and mobile smoke tests or investigating delivery |
| [contribute-appsflyer-defold](.agents/skills/contribute-appsflyer-defold/SKILL.md) | Changing the SDK and preparing a contribution to the fork or upstream |
