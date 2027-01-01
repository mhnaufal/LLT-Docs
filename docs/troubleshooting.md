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

## The free test version installer

- **The download stops or is slow.** The installer tries again by itself when the connection drops. It waits 2, 5, 10, 20 and 30 seconds between tries. It stops after 6 tries in a row that add no bytes. If it still stops, run the same line again. It continues from the files already in `%LOCALAPPDATA%\LiveLocalTranslator-setup`.
- **Not enough free space.** Free space on the system drive (C:), then run the same line again.
- **The script says the package is already installed.** The same version is already on this PC, and nothing changed. To switch between the CPU and CUDA packages, run the line that the message shows.
- **Live Local Translator is open during an update.** Close the app, then press Enter in the PowerShell window. If the app is still open, the installer stops. Run the same line again.
- **The message says the test build ended on a date.** The 30 days of this test build are over. The app still opens and keeps your data, but it translates nothing. Install a newer test build when one is available: run the same line again.
- **You selected No at the administrator prompt.** The app and the certificate were not installed. The downloaded files stay on the PC, so you can run the same line again without a new download.

See [Install the free test version](./app/install.md#install-the-free-test-version).

## Where to get help

- Feedback form: [Suggestions and feedback](./feedback.md)
- Email: [mhnpratama@gmail.com](mailto:mhnpratama@gmail.com)
- Game tap issues: [LLT-Game-Injection issues](https://github.com/mhnaufal/LLT-Game-Injection/issues)
- Documentation issues: [LLT-Docs issues](https://github.com/mhnaufal/LLT-Docs/issues)
