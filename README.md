# Nebuchadnezzar for macOS

Run **Nebuchadnezzar** on Apple silicon with the built-in ARM64 game runtime and a native macOS launcher. Wrapper **1.0.0** supports the **GOG 1.4.9 Windows build (63132)** and the optional **The Adventures of Sargon** campaign.

[Download the macOS wrapper v1.0.0](https://github.com/ProfDrLuigi/MacRecomp_Nebuchadnezzar/releases/download/v1.0.0/Nebuchadnezzar-1.0.0-macos-arm64.zip) · [Release notes and checksum](https://github.com/ProfDrLuigi/MacRecomp_Nebuchadnezzar/releases/tag/v1.0.0)

## Requirements

- Apple silicon with macOS 26.6 or later and Metal 4 support.
- Your own GOG copy of Nebuchadnezzar. The wrapper includes the native runtime and its dependencies. The game files come from your installation.
- Allow approximately 4 GB of free space for the first import and temporary extraction. Keep additional space available for saves and reimports.

## Getting started

1. Unzip the release and open **Nebuchadnezzar.app**.
2. Select **Import game…** and choose the installed game directory containing `binary/win/nebuchadnezzar.exe`, `data` and the GOG metadata. You can also select the GOG offline setup EXE with its accompanying BIN files in the same folder.
3. For a separate copy of **The Adventures of Sargon**, select **Add Sargon…** and choose the DLC setup EXE or its extracted folder. The launcher detects Sargon automatically when the game folder already contains the expansion.
4. Select **Play**. Open **Campaign** in the game to reach **The Adventures of Sargon**.

The launcher verifies the files and keeps a local copy. You can play offline without GOG Galaxy, Wine, CrossOver, Rosetta or a compiler. The original installation stays intact.

## Features

- Native Metal presentation with an optional performance HUD.
- MetalFX spatial upscaling from 100% to 200% and a 25–144 FPS cap.
- Optional VideoToolbox frame generation on compatible hardware.
- Launcher text follows your macOS language. Change the game language in the game's own settings.
- A Finder shortcut to the imported game files. Hold **Option** while opening the app to show the launcher again after selecting **Don’t show again**.
- [Quiver Launcher integration](QUIVER.md).

The standalone app keeps the game under `~/Library/Application Support/PCNative/Nebuchadnezzar/GameData`. Saves, settings and mods are stored under `Windows/users/wintomac/Documents/NeposGames/Nebuchadnezzar` in the same support directory. The runtime log is in `Logs/runtime.log`.

## Screenshots

![Nebuchadnezzar launcher before import](screenshots/launcher.png)

![Main menu on Apple silicon](screenshots/main-menu.jpg)

![The Adventures of Sargon in the campaign selector](screenshots/sargon.jpg)

![The first Sargon mission in Assur](screenshots/assur.jpg)

## Credits

Nebuchadnezzar belongs to its original developers and publishers. This independent wrapper uses the [PCNative port](https://github.com/ProfDrLuigi/PCNative/tree/main/ports/nebuchadnezzar), wintomac and innoextract. See the [development notes](dev/README.md) and bundled license notices.
