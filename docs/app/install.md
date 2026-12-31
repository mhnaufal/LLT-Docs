---
title: Install the app
sidebar_position: 1
description: Requirements, installation from the Microsoft Store, and the first translation.
---

# Install the app

## Requirements

- Windows 11 (build 22000 or newer), 64-bit.
- An NVIDIA GPU is optional. When one is present, the app uses CUDA. Otherwise it uses the CPU.

Nothing else is needed. The OCR and translation engines, and the default language pair, are inside the app package.

## Install

The app is distributed through the Microsoft Store. The Store submission is still open; this page will name the Store listing when it is live.

## Install the free test version

The free test version is the same app. It has every feature and no monthly limit. The Microsoft Store will be the normal way to install the app later.

The free test version is a test build. It translates until a date 30 days after its build date. **Settings > About** shows the date on the Version row. After that date, translation stops. The app still opens and keeps your settings and models. A newer test build translates again: run the same line as below.

### What you need

- 64-bit Windows 11, build 22000 or newer (x64). ARM64 Windows is not supported.
- `curl.exe`. Windows 11 includes it.
- A normal user account. Do not run the installer as the SYSTEM account.

### Install

1. Open a PowerShell window. Select **Start**, type `PowerShell`, then select **Windows PowerShell**.
2. Paste this line and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -c "irm https://llt-docs.vercel.app/install.ps1 | iex"
   ```

3. Read the plan. The installer shows the package it will install, for example `1.1.0-cpu` or `1.1.0-cuda`, and the reason for the choice.
4. Answer the question. Type `Y` to install, `N` to cancel, or type `cpu` or `cuda` to choose the other package.
5. Windows shows an administrator prompt to add the test certificate. Select **Yes**.
6. Wait for the download and the install to finish.
7. Start the app from the Start menu: **Live Local Translator**.

The download is about DOWNLOAD_SIZE_CPU MB for the CPU package and about DOWNLOAD_SIZE_CUDA MB for the CUDA package. The installer also downloads the Windows frameworks that the app needs.

The installer script is not signed. You can read it first at https://llt-docs.vercel.app/install.ps1.

### CPU or CUDA

The installer looks at the graphics card of this PC. It suggests the CUDA package only when the PC has a supported NVIDIA card and a new enough driver:

- Compute capability 7.5, 8.6, 8.9 or 12.0: GeForce GTX 16, RTX 20, RTX 30, RTX 40 or RTX 50 series.
- NVIDIA driver 580 or newer.

For every other PC, the installer suggests the CPU package. This includes PCs with an AMD or Intel graphics card. Both packages translate in the same way. CUDA is faster when the PC supports it.

To choose the other package, type `cpu` or `cuda` at the question. The installer shows the plan again for your choice. If you choose `cuda` on a PC without a supported card, the installer warns you that the app would use the CPU instead.

The version names are `1.1.0-cpu` and `1.1.0-cuda` for release 1.1.0. **Settings > About** shows the version that is installed. Later releases use the same form, for example `1.1.1-cpu` and `1.1.1-cuda`.

### The test certificate

Windows installs an app only when a trusted certificate signs it. Microsoft does not issue the certificate that signs this test app. So the installer adds the public part of that certificate to the **Trusted People** certificate store on this PC. Windows shows one administrator prompt for this step.

In plain words: this PC will then trust every package that is signed with that key. Only add this certificate if you test the free test version. Do not add it on a PC that you cannot change later.

The app itself is installed with your normal user account, not as an administrator.

If you select **No** at the administrator prompt, nothing changes on this PC.

### Update

To update to a newer test build, run the same line again. The installer keeps the package type that you have. For example, a PC with `1.1.0-cpu` gets the CPU package of the new release. Your settings, dictionary and models stay.

### Uninstall

1. Open **Settings > Apps > Installed apps**.
2. Select **Live Local Translator**, then select **Uninstall**.
3. To remove the test certificate too, press Windows+R, type `certlm.msc` and press Enter.
4. Open **Trusted People > Certificates**.
5. Find the certificate with thumbprint `24D44170B42D4237A71E0DA7B0E7B17C0F8C7829`. The window shows it with spaces and starts with `24 d4 41 70`.
6. Right-click the certificate and select **Delete**.

You can keep the certificate if you will install a test build again. The app is removed either way.

## Run it the first time

1. Start the app.
2. Select **Live** to keep reading one region, or **Open file** to try the app on a picture.
3. Set the region. See [Input modes](./modes.md) for each mode.
4. Read the translation in the overlay.

## What comes next

- [Input modes](./modes.md): Snip, Paste, Open file, Type, Live.
- [Languages](./languages.md): which pairs are included and how to add another one.
- [Settings](./settings.md): overlay style, colours, and the game tap switch.
- [Hotkeys](./hotkeys.md): the five global hotkeys.
- [Profiles and regions](./profiles.md): save a setup per game.
- [Dictionary](./dictionary.md): your own pre-translated lines.
