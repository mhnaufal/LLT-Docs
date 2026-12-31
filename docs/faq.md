---
title: FAQ
sidebar_position: 6
description: Short answers about offline use, models, games, audio and versions.
---

# FAQ

## Does the app work offline?

Yes. The OCR, the translation model and the default language pair are inside the package. The only network access is a language pair that you ask for.

## Does the app send anything to the cloud?

No. There is no cloud OCR, no cloud translation, no telemetry and no update check.

## Does the app read game audio?

No. Sound transcription is not planned.

## Why is only an NVIDIA GPU supported?

CUDA is supported. AMD and Intel GPUs run on the CPU path, without GPU acceleration.

## Does the app inject into games?

No. The app never injects. The app is built for the Microsoft Store, and a free test version is available now: see [Install the free test version](./app/install.md#install-the-free-test-version). The optional game tap is a separate program that you download and start yourself. See [Game tap](./game-tap/index.md).

## Can I use the game tap on an online game?

No. Single-player games only. Anti-cheat systems treat an injected DLL as cheating. See [Safety](./game-tap/safety.md).

## Is the browser add-on required?

No. The add-on is optional. The app reads subtitles off the screen by default.

## Why does my antivirus flag the injector?

The binaries are unsigned and an injector looks like malware to a heuristic scanner. See [Antivirus and false positives](./game-tap/antivirus.md).

## Is there a paid version?

A free test version is available now. It has every feature and no monthly limit. It is a test build: it stops translating 30 days after its build date. The app still opens and keeps your data.

A one-time paid unlock is planned. Its price and limits are not decided yet.
