---
title: Safety
sidebar_position: 3
description: Single-player only, what the companion changes, and why the app does not inject.
---

# Safety

## Single-player games only

Never use the companion on an online game or a game with anti-cheat. An injected DLL is what anti-cheat systems treat as cheating. They can ban the account, and the ban is not reversible.

Use it on single-player games that you own.

## What the companion does

- It attaches to the game process that you name.
- It loads a tap DLL into that process.
- It reads the lines the game displays through the engine's text functions.
- It sends each line to the app over a local named pipe.

## What the companion does not do

- It does not change game files for the tap itself. The optional UE4SS route for Unreal games does place a mod folder in the game directory.
- It does not install anything: no installer, no service, no scheduled task, no background start.
- It does not contact the network.
- It does not write to the game's memory except for what the injection and the tap hook need.

## Why the app does not inject

The app is built for the Microsoft Store. Store policy treats process injection as unsafe, and anti-cheat systems treat it the same way. For that reason the app never injects. The injection lives in this separate, free tool that you download and start by hand.

## Experimental status

The companion is experimental. It is tested on a small set of games. Test a game and check the log before you rely on it.
