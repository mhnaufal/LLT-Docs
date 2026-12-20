---
title: FAQ
sidebar_position: 6
description: Short answers about offline use, models, games, audio and tiers.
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

No. The app is in the Microsoft Store and never injects. The optional game tap is a separate program that you download and start yourself. See [Game tap](./game-tap/index.md).

## Can I use the game tap on an online game?

No. Single-player games only. Anti-cheat systems treat an injected DLL as cheating. See [Safety](./game-tap/safety.md).

## Is the browser add-on required?

No. The add-on is optional. The app reads subtitles off the screen by default.

## Why does my antivirus flag the injector?

The binaries are unsigned and an injector looks like malware to a heuristic scanner. See [Antivirus and false positives](./game-tap/antivirus.md).

## Is there a paid version?

The plan is a free tier with a monthly limit and a one-time paid unlock. The exact limits are not final. This page will describe the tiers when they are decided.
