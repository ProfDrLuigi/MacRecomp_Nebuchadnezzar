# Quiver integration

The [manifest](recomplauncher.json) uses the GOG Windows edition of Nebuchadnezzar 1.4.9 (63132). Select the installed game folder or the GOG offline installer EXE. The optional Sargon input accepts its own installer or extracted files.

- Setup runs `--prepare --home={data} --game={input:game} --addon={input:addon}`. An empty optional input preserves an existing verified expansion or uses the expansion in the game folder.
- Running `--prepare --home={data}` again verifies the stored files.
- Direct launch uses `--play --home={data}`.
- The game lives in `{data}/GameData`. Local saves and settings are in `{data}/Windows`, with the runtime log in `{data}/Logs/runtime.log`.
- Exit code 20 signals an invalid import, missing files or unsupported launch arguments.

The manifest passed the RecompLauncher JSON schema check. The setup and launch commands were tested with a matching installed game folder.
