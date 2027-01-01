---
title: Developer guide
sidebar_position: 9
description: Where the source code lives and how each part is built.
---

# Developer guide

This site documents how to **use** the product. The game tap and this site are open source. The source code of the app, which also contains the browser add-on, is not public.

| Part | Repository | Stack |
| --- | --- | --- |
| The app | Not public | C++23, C++/WinRT, WinUI 3, Windows App SDK, MSIX |
| Browser add-on (LLT Caption Tap) | Part of the app repository, which is not public (`research/text-tap/`) | plain JavaScript, MV3 for Chrome and Edge, MV2 for Firefox |
| Game tap (LLT Game Injection) | [mhnaufal/LLT-Game-Injection](https://github.com/mhnaufal/LLT-Game-Injection) | C++20, C#; MinHook; one tap per engine |
| This site | [mhnaufal/LLT-Docs](https://github.com/mhnaufal/LLT-Docs) | Docusaurus 3, TypeScript |

## The app

The app's source code, build notes and design documents are not public.

- The app is written in C++23 with C++/WinRT, WinUI 3 and Windows App SDK.
- It ships as an MSIX package. The language models are bundled into the package.
- The tests are written with GoogleTest.

## The browser add-on

The add-on's source is part of the app repository, which is not public. It is two plain, unminified scripts plus a manifest. There is no build step for the package that the stores receive. Store packages are zipped by a script in the same folder.

## The game tap

- Each folder has its own `build.ps1`: `core/`, `loader/`, `shim-unreal/`.
- The GitHub Actions workflow builds and tests the companion, zips the release files, and creates a GitHub Release on a `v*` tag.
- `LltTap.Managed.dll` compiles against the game's own UnityEngine assemblies, so it is built locally with `loader\build.ps1 -GameDir "<game folder>"`.

## This site

- Content is Markdown under `docs/`.
- `npm install`, `npm start` for a local server, `npm run build` for the production build.
- Corrections are welcome as a pull request or an issue on the docs repository.

## Licence

The app is all rights reserved and free to use for testing. The browser add-on and the game tap companion are MIT. See [Licence](./licence.md).
