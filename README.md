# Ultra Hard Streak

A small Lua mod for **The Binding of Isaac: Repentance** that tracks Ultra Hard
challenge win streaks.

## Rules

- Consecutive wins count up from `1`; a win after losses starts at `1`.
- Consecutive losses count down from `-1`; a loss after wins starts at `-1`.
- Restarting resets a positive streak to `0`, but preserves a negative streak.
- Continuing the same saved run keeps it active.
- The best streak, number of wins, and number of attempts are saved per Isaac
  save slot.
- Current and best streaks are shown on a paper note when Ultra Hard is paused.

The pause-screen note and all streak tracking work without additional
dependencies or launchers.

## Install for development

Run:

```powershell
.\install.ps1
```

The default game path is:

```text
D:\SteamLibrary\steamapps\common\The Binding of Isaac Rebirth
```

Use a different path when needed:

```powershell
.\install.ps1 -GamePath "C:\Program Files (x86)\Steam\steamapps\common\The Binding of Isaac Rebirth"
```

Enable the mod from Isaac's `Mods` menu, then start challenge `34: Ultra Hard`.

## Debugging

Set `EnableDebugConsole=1` in Repentance's `options.ini`. Open the console with
the grave/tilde key while in a run.

Useful commands:

```text
challenge 34
restart
```

Lua errors are written to the game's `log.txt`.

## Workshop

Use the uploader bundled with the game:

```text
The Binding of Isaac Rebirth\tools\ModUploader\ModUploader.exe
```

Upload the installed mod directory from the game's `mods` folder. Keep
`metadata.xml` after the uploader adds the Workshop item ID so future uploads
update the same item.
