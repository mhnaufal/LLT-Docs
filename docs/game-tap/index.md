---
title: Install and run
sidebar_position: 1
description: Download LLT Game Injection, check it, attach it to a game, and switch the app to the game tap source.
---

# Game tap: install and run

**LLT Game Injection** is a separate, free companion for the app. It reads the text that a running game displays and sends each line to the app over a local named pipe.

> **Single-player games only.** Never use this tool on an online game or a game with anti-cheat. An injected DLL is what anti-cheat systems treat as cheating, and they can ban the account.

## Requirements

- Windows 10 (version 2004 or newer) or Windows 11, 64-bit.
- The app installed. It does the translating.
- A supported game. See [Supported games](./supported-games.md).

## Download

1. Open [the Releases page](https://github.com/mhnaufal/LLT-Game-Injection/releases).
2. Download the `.zip` file from the newest release.
3. Check the `.zip.sha256` file next to it if you want to confirm the download.

There is no installer. The unpacked folder is the program.

## Install

1. Unpack the archive into a folder that you own, for example `Documents\LLT-Game-Injection`.
2. Open a terminal in that folder.
3. Run the check:

   ```
   tapdriver.exe --check
   ```

   Every line must say `exists`, and the exit code must be 0. The first line shows the version and the contract number.

   ```
   version       0.1.0  contract 1
   unity.mono    ...\LltTap.Native.dll  exists
   unity.il2cpp  ...\LltTap.Il2Cpp.dll  exists
   unreal        ...\LltUnrealShim.dll  exists
   injector      ...\llt-inject.exe  exists
   ```

   If a line says `MISSING`, the archive was not unpacked completely. Download it again.

   **Unity Mono games:** the 0.1.0 archive does not include `LltTap.Managed.dll`, which `LltTap.Native.dll` starts. The check still says `exists` for `unity.mono`, because it only looks for `LltTap.Native.dll`. Unity Mono games do not work with the current download. Unity IL2CPP games and Unreal Engine 4.27 and 5.4 games are not affected.

## Run with a game

1. Start the game.
2. Run the driver and name the game process, for example:

   ```
   tapdriver.exe Game_x64
   ```

   The driver finds the right tap, injects it and starts sending lines.
3. In the app: open **Settings** and turn **Game tap** on.
4. In the app: start Live and select **Game tap** as the source.
5. The app translates each new line and updates the overlay.

To stop, stop Live in the app or close `tapdriver.exe`.

## The files

| File | Role |
| --- | --- |
| `tapdriver.exe` | Attaches to the game, reads the tap's output, classifies the lines, publishes them to the app |
| `llt-inject.exe` | Loads a tap DLL into the game process |
| `LltTap.Native.dll` | Tap for Unity games that use Mono. Not usable with the current 0.1.0 download: `LltTap.Managed.dll` is not in the archive |
| `LltTap.Il2Cpp.dll` | Tap for Unity games that use IL2CPP |
| `LltUnrealShim.dll` | Tap for Unreal Engine 4.27 and 5.4 |
| `tap-ue4ss\Scripts\main.lua` | Optional UE4SS mod for Unreal games |

`tapdriver.exe` alone does nothing. It needs the injector and at least one tap DLL.

## Next

- [Supported games](./supported-games.md)
- [Safety](./safety.md)
- [Antivirus and false positives](./antivirus.md)
- The companion's own guides: [README](https://github.com/mhnaufal/LLT-Game-Injection/blob/main/README.md) and [COMPANION.md](https://github.com/mhnaufal/LLT-Game-Injection/blob/main/COMPANION.md).
