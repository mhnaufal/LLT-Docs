---
title: Supported games
sidebar_position: 2
description: Which engines have a tap, and why other games show no text.
---

# Supported games

The companion carries one tap per engine. `tapdriver.exe --check` lists the taps in your archive.

| Engine | Tap | Notes |
| --- | --- | --- |
| Unreal Engine 4.27 and 5.4 | `LltUnrealShim.dll`, plus the optional UE4SS Lua mod in `tap-ue4ss\` | Tested on single-player titles |
| Unity, Mono | `LltTap.Native.dll` | Needs `LltTap.Managed.dll` beside it |
| Unity, IL2CPP | `LltTap.Il2Cpp.dll` | |

## Why a game shows no text

A tap is a hook on the engine's own text functions. It works when the game draws its subtitles through those functions.

A game can show no text when:

- it uses an engine with no tap (for example a custom engine);
- it draws text with its own renderer that bypasses the engine's text functions;
- the subtitle is an image or a pre-rendered texture, not text;
- the text is in a language the app does not translate. See [Languages](../app/languages.md).

## Unreal games and UE4SS

The UE4SS Lua mod is an optional route for Unreal games. It places a mod folder inside the game directory. Follow the notes in the companion repository if you use it.

## Reporting a game

When you report a game, include:

- the output of `tapdriver.exe --check`;
- the game name, engine and version;
- the log line the app wrote when the companion connected, or the fact that there is none.

Send it to [mhnpratama@gmail.com](mailto:mhnpratama@gmail.com) or open an issue on [GitHub](https://github.com/mhnaufal/LLT-Game-Injection/issues).
