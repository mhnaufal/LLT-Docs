---
title: Profiles and regions
sidebar_position: 6
description: Save the regions and the style for one game, and get the regions back after a restart.
---

# Profiles and regions

## Regions

A **region** is one rectangle that the app reads. Live can use several regions at the same time. Each region has its own overlay box, and the app reads all regions in one capture pass.

You can:

- **Add** a region, and **remove** a region.
- **Focus** a region with the [Focus region hotkey](./hotkeys.md) to say which box "move it" applies to.
- **Move** and **resize** a region while it is unlocked.

## Regions come back after a restart

The app remembers the regions of the last Live session. When you start the app again, the regions are there, even if you never save a profile.

## Profiles

A profile is one saved setup for one game. It records:

- the game process name;
- the source language and the target language;
- the model, when one is pinned;
- the regions, and the overlay style of each region.

Use **Remember profile** to save the current setup. **Forget profile** removes it. The profile list shows the saved profiles.

## A profile is per game

The app tells games apart by process name. A profile for one process does not change the regions of another process.

## Where profiles are saved

Profiles are saved in the settings file as one JSON array under `profiles`. Regions from the last session are saved under `live.regions`.
