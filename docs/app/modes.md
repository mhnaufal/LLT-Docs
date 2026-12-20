---
title: Input modes
sidebar_position: 2
description: Snip, Paste, Open file, Type and Live, and how the overlay behaves.
---

# Input modes

The app has five ways to get text. All five end the same way: the translated text is in the overlay.

| Mode | You do | The app does |
| --- | --- | --- |
| **Snip** | Press the hotkey and drag a rectangle | Reads that region once, translates it, shows the overlay |
| **Paste** | Paste an image from the clipboard | Reads the image, translates it, shows the overlay |
| **Open file** | Pick a `.png` or `.jpg` file | Reads the picture in bands, translates it, shows the overlay |
| **Type** | Type or correct the recognised text | Translates what you typed. The translation follows each edit |
| **Live** | Pick one region, then leave it | Watches the region. When the text changes, it reads, translates and updates the overlay |

## Snip

Snip is for one-off text: a menu, a tooltip, an error message.

1. Press the hotkey.
2. Drag a rectangle around the text.
3. Read the overlay.

## Paste and Open file

Both are for a picture you already have: a screenshot in the clipboard, or a saved file.

- **Paste** reads the clipboard image.
- **Open file** reads a `.png` or `.jpg` file. The app reads the whole picture in overlapping bands. This finds text on artwork backgrounds better than a single pass.

## Type

Type shows the recognised text in an editable field. Correct it, then read the translation. Use it when OCR got a word wrong.

## Live

Live is the main mode for games and videos.

1. Set one region around the subtitle area.
2. The app watches that region.
3. When the text in the region changes, the app reads it, translates it and updates the overlay.

You can use more than one region at the same time. Each region has its own overlay box, and the app reads all regions in one capture pass.

## The overlay

- The overlay is a **separate translation box**. It is not drawn over the original text.
- It stays on top of other windows.
- You can move it and resize it.
- Font size, text colour, background colour and opacity are set in [Settings](./settings.md).
- The app saves the overlay style for each game.

## Text sources for Live

Live reads the screen by default. Two optional helpers can send text instead:

- **Browser add-on** sends the caption line of a video page. See [Browser add-on](../browser-addon/index.md).
- **Game tap** sends the text a game displays. See [Game tap](../game-tap/index.md).

Turn the game tap on in [Settings](./settings.md), then select it as the source in the Live window.
