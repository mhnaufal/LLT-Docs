---
title: Hotkeys
sidebar_position: 5
description: The five global hotkeys, their defaults, and how to change them.
---

# Hotkeys

The app registers five global hotkeys. They work while another window has the focus.

| Hotkey | Default | Action |
| --- | --- | --- |
| Snip | `Ctrl+Alt+S` | Start Snip: drag a rectangle, then read and translate it. While Live is running, Snip sets a new rectangle for the focused region and restarts the session |
| Live | `Ctrl+Alt+L` | Start or stop Live |
| Overlay | `Ctrl+Alt+O` | Show or hide the overlay |
| Original | `Ctrl+Alt+R` | Show or hide the original text |
| Focus region | `Ctrl+Alt+F` | Move the focus to the next region |

## Change a hotkey

1. Open **Settings**.
2. Select the hotkey box for the action.
3. Press the new combination.

If Windows refuses the combination, the app refuses it too and keeps the old value. A hotkey that cannot be registered is not guessed at.

## Where hotkeys are saved

Hotkeys are saved in the settings file as text, for example `"Ctrl+Alt+S"`. You can edit them by hand while the app is closed.
