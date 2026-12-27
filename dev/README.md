# Wrapper development

Use Apple silicon, the Xcode command-line tools and Python 3. The wrapper uses the signed PCNative Nebuchadnezzar 1.0.0 app for GOG 1.4.9 (63132) as a private build input. The original launcher comes from [PCNative](https://github.com/ProfDrLuigi/PCNative/tree/main/ports/nebuchadnezzar). Its starting SHA-256 is `2c1a3b7599ef14d80e69e484e5d2b5ef769d3da8b7068919da3a0c4e5eecb163`.

```sh
python3 -B dev/package.py \
  --local-app "/path/to/Nebuchadnezzar.app" \
  --installer-tools "/path/to/installer-tools" \
  --output "/path/to/build/Nebuchadnezzar.app"
```

The installer tools directory contains the pinned ARM64 innoextract 1.9 executable and the four associated license files. The helper is available in the [OutRun 2006 wrapper 1.0.3](https://github.com/ProfDrLuigi/MacRecomp_Outrun_2006_Coast2Coast/releases/tag/v1.0.3) under `Contents/MacOS/innoextract`. The license files are in `Contents/Resources/Port Licenses`. The [installer build recipe](https://github.com/ProfDrLuigi/MacRecomp_Outrun_2006_Coast2Coast/blob/main/dev/installer-tools.py) records its dependencies.

The builder verifies the source signature, the pinned manifest, the native host, frameworks, icon and three C++ runtime DLLs. It produces a compact catalog of relative paths and hashes for 39,611 base files and 432 expansion files. The output is ad-hoc signed. The release ZIP contains the wrapper app and `recomplauncher.json` at its root. Keep original game files, build intermediates, native binaries and personal data outside Git.

## Private tests

```sh
app="/path/to/Nebuchadnezzar.app/Contents/MacOS/Nebuchadnezzar"
state="/path/to/private-test-state"
"$app" --prepare --home="$state" --game="/path/to/GOG-installation"
"$app" --prepare --home="$state" --addon="/path/to/Sargon"
"$app" --verify-assets --home="$state"
"$app" --check-layout --home="$state"
MTL_HUD_ENABLED=1 SDL_AUDIO_DRIVER=dummy "$app" --play --home="$state"
```

The importer verifies the staged files before exchanging the game directory. A missing or invalid file leaves the previous import in place. The GOG installer reader extracts only the game paths and product metadata. The Windows setup program is never executed.

The standalone launcher and the extracted ZIP passed strict code-signature checks. The matching installed GOG files were tested on macOS 27.3. A base-only import and a later Sargon import both passed. The native game reached the main menu, the campaign selector and the first Sargon mission in Assur. A failed expansion import preserved the local game and test save. The offline setup path was checked with invalid input. A complete offline installer was unavailable for a successful extraction test.
