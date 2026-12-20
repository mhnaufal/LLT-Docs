---
title: Settings
sidebar_position: 4
description: Overlay style, colours, hotkeys and the game tap switch.
---

# Settings

## Overlay

| Setting | Effect |
| --- | --- |
| Font size | Size of the translated text in the overlay |
| Text colour | Colour of the translated text |
| Background colour | Colour behind the translated text |
| Opacity | How much the background shows through |

The app saves the overlay style for each game.

## Game tap

The **Game tap** switch lets the app listen for text from [LLT Game Injection](../game-tap/index.md) on a local named pipe.

- The switch is off until you turn it on.
- The app never starts the companion and never changes its files.
- The companion sends its version and contract number first. The app writes both to the status line, so a bug report starts from the same numbers as `tapdriver.exe --check`.

## Where settings are saved

Settings are saved with the app's own data. They stay when the app is closed and started again.
