# Working on AppsFlyer for Defold

This public Kelev Games fork ships the measurement client in `appsflyer/` and the native extension in `extension-appsflyer/`. The root `game.project` declares the library directories and boots the example in `sample/`.

- To add the SDK to a game or wire its measurement preference, use [integrate-appsflyer-defold](.agents/skills/integrate-appsflyer-defold/SKILL.md).
- To verify a build, investigate a callback, or test delivery or deep links, use [test-appsflyer-defold](.agents/skills/test-appsflyer-defold/SKILL.md).
- To change the Lua client, native bridge, SDK pins, or public API, use [contribute-appsflyer-defold](.agents/skills/contribute-appsflyer-defold/SKILL.md).

Run `lua tests/client.lua` from the repository root for the Lua client contract. Use the versions and Bob build commands in [CI](.github/workflows/bob.yml) for platform changes. The [test guide](tests/README.md) covers runtime checks, and the [verification table](README.md#verification) records the evidence behind public claims.

Bob mounts the directory containing a settings override and Extender receives native build inputs. Keep the Dev Key outside both the checkout and the settings directory. For live testing, inject it locally into a copy of the completed test bundle before signing. Keep raw SDK logs and credential-bearing bundles private.

## Release packaging

From the release commit, package the two library directories declared in `game.project` together with the project manifest and notices. Attach the ZIP to the matching GitHub release under the filename used by the README. Verify its public download URL with Bob in a separate consuming project.

```sh
mkdir -p dist
git archive --format=zip --prefix=appsflyer-defold/ -o dist/appsflyer-defold.zip HEAD -- game.project appsflyer extension-appsflyer LICENSE NOTICE
```
