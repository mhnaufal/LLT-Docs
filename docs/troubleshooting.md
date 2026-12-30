---
title: Troubleshooting
sidebar_position: 5
description: Common problems and the first thing to check for each one.
---

# Troubleshooting

## The app shows nothing for my region

1. Make the region smaller. Include the subtitle text only.
2. Check the source: the screen, the [browser add-on](./browser-addon/index.md) or the [game tap](./game-tap/index.md).
3. For a game with an animated or busy background, use **Live** and move the region off the artwork.
4. For a picture file, use **Open file**. The app reads the picture in overlapping bands.

## The add-on installed but the app receives no captions

1. Open the browser console and play the video. One warning that starts with `llt:` is expected when the app is not installed.
2. Confirm the app is installed on the same computer.
3. Restart the browser after the app's first run.
4. See [Browser add-on](./browser-addon/index.md).

## `tapdriver.exe --check` prints `MISSING`

The archive was not unpacked completely. Unpack the `.zip` again into an empty folder and run the check.

## `tapdriver.exe` cannot run the injector: `(5)` or `(2)`

- `(5)`: access denied.
- `(2)`: file not found.

Antivirus software removed or blocked `llt-inject.exe`. Restore the file from the zip, then report the false positive. See [Antivirus and false positives](./game-tap/antivirus.md).

## The game tap connects but the transcript stays empty

1. Check that the game engine has a tap. See [Supported games](./game-tap/supported-games.md).
2. Play until dialogue appears on screen.
3. Check that the app has the pair you need. See [Languages](./app/languages.md).
4. Report the game with the `--check` output and the app's log line.

## The app says the contract numbers differ

The companion and the app speak different versions of the verdict protocol. The app keeps working and ignores verdict kinds it does not know. Update the companion to the newest release.

## Where to get help

- Feedback form: [Suggestions and feedback](./feedback.md)
- Email: [mhnpratama@gmail.com](mailto:mhnpratama@gmail.com)
- Game tap issues: [LLT-Game-Injection issues](https://github.com/mhnaufal/LLT-Game-Injection/issues)
- Documentation issues: [LLT-Docs issues](https://github.com/mhnaufal/LLT-Docs/issues)
