---
title: Settings
sidebar_position: 4
description: Every setting the app has, with its default and its range.
---

# Settings

Open **Settings** from the main window. Settings is one searchable list: type in the search box to filter the rows.

## Overlay style

| Setting | Default | Range or values |
| --- | --- | --- |
| Font | Segoe UI | Any installed font |
| Font size | 22 | 6 to 96 |
| Bold | On | On or off |
| Text colour | White (`#FFFFFF`) | Colour picker |
| Background colour | `#CC101018` | Colour picker. The alpha value is the opacity |
| Outline | On | On or off, plus an outline colour (default black) |
| Width | 520 | 120 to 4000 |
| Height | 140 | 40 to 2000 |

The background colour holds the opacity in its alpha value. `#CC` is about 80 percent opaque.

## Overlay behaviour

- You can move an overlay box while it is unlocked. When you place it, it locks.
- A locked box ignores the pointer. Mouse clicks go to the window below it.
- In the Live window, **Show original** adds the text the app read to the overlay.
- In the Live window, **Hide overlay** hides the box. Select it again to show the box.
- **Always on top** keeps the Live window above other windows.

## Language

| Setting | Default |
| --- | --- |
| Source language | Japanese (`ja`) |
| Target language | English (`en`) |

**Swap** exchanges the source and the target.

## Region marker

| Setting | Default |
| --- | --- |
| Marker colour | Amber, `#E6FFB020` |

The region marker is the thin outline that shows which rectangle Live is reading. It is a visual aid only. It is not part of the translation.

## Theme

| Setting | Default |
| --- | --- |
| Theme | Dark |

The other value is Light.

## Game tap

| Setting | Default | Notes |
| --- | --- | --- |
| Game tap | Off | Turns on the local pipe listener for [LLT Game Injection](../game-tap/index.md) |
| Tap silence | 5 seconds | How long a connected companion may send nothing before the window shows a status note |

A quiet companion is not an error. A silent cutscene is normal, so the app never moves a session back to OCR on silence.

## Dictionary and profiles

The dictionary and the per-game profiles have their own pages:

- [Dictionary](./dictionary.md)
- [Profiles and regions](./profiles.md)
- [Hotkeys](./hotkeys.md)

## The settings file

The app saves settings as one flat JSON object in its own data folder. If the file is corrupt, the app starts with the defaults and does not fail.

Some keys hold values that the window does not show as controls:

| Key | Meaning |
| --- | --- |
| `overlay.includeInCapture` | Off by default. The box stays out of screen captures, so Live cannot read its own translation. Turn it on to record the box with OBS |
| `dictionary.path` | The path of the user's [dictionary](./dictionary.md) file. Empty is the normal state |
| `tap.enabled` | The same value as the **Game tap** switch |
| `tap.silenceSeconds` | The same value as **Tap silence** |
