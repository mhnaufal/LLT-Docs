---
title: Developer guide
sidebar_position: 9
description: Where the source code lives and how each part is built.
---

# Developer guide

This site documents how to **use** the product. The source code and its build notes are in three repositories.

| Part | Repository | Stack |
| --- | --- | --- |
| The app | [mhnaufal/LiveLocalTranslator](https://github.com/mhnaufal/LiveLocalTranslator) | C++23, C++/WinRT, WinUI 3, Windows App SDK, MSIX |
| Browser add-on (LLT Caption Tap) | the app repository, under `research/text-tap/` | plain JavaScript, MV3 for Chrome and Edge, MV2 for Firefox |
| Game tap (LLT Game Injection) | [mhnaufal/LLT-Game-Injection](https://github.com/mhnaufal/LLT-Game-Injection) | C++20, C#; MinHook; one tap per engine |
| This site | [mhnaufal/LLT-Docs](https://github.com/mhnaufal/LLT-Docs) | Docusaurus 3, TypeScript |

## The app

- Build, deploy and test steps: `README_DEV.md` in the app repository.
- Decisions and contracts: `docs/ARCHITECTURE.md`.
- Models are not in git. They are staged by `scripts/fetch-models.ps1` and bundled into the MSIX package.
- Tests: GoogleTest console executable under `tests/`.

## The browser add-on

The add-on is two plain, unminified scripts plus a manifest. There is no build step for the package that the stores receive. Store packages are zipped by a script in the same folder.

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
