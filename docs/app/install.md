---
title: Install the app
sidebar_position: 1
description: Requirements, install the free test version, the Microsoft Store later, and the first translation.
---

# Install the app

## Requirements

- Windows 11 (build 22000 or newer), 64-bit.
- An NVIDIA GPU is optional. The CUDA package (not published yet) uses a supported NVIDIA card. Every other PC uses the CPU package.

Nothing else is needed. The OCR and translation engines, and the default language pair, are inside the app package.

## Install

The app is not in the Microsoft Store yet. A free test version is available now: see [Install the free test version](#install-the-free-test-version). The Microsoft Store will be the normal way to install the app later.

## Install the free test version

The free test version is the same app. It has every feature and no monthly limit. The Microsoft Store will be the normal way to install the app later.

The free test version is a test build. It translates until a date 30 days after its build date. **Settings > About** shows the date on the Version row. After that date, translation stops. The app still opens and keeps your settings and models. When a newer test build is published, run the same line again. If the installer says 'A newer one is coming', there is no newer build yet.

### What you need

- 64-bit Windows 11, build 22000 or newer (x64). ARM64 Windows is not supported.
- A normal user account.
- You also need to be an administrator of this PC, or know an administrator password, to add the test certificate once.

### Install

1. Open a PowerShell window. Select **Start**, type `PowerShell`, then select **Windows PowerShell**.
2. Paste this line and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -c "irm https://llt-docs.vercel.app/install.ps1 | iex"
   ```

3. Read the plan. The installer shows the package it will install, for example `1.1.2-cpu`, and the reason for the choice.
4. Answer the question. Type `Y` to install or `N` to cancel. When both packages are published (CPU and CUDA), you can also type `cpu` or `cuda` to choose the other package.
5. The installer downloads the package and the Windows frameworks, then checks them. The download can take a long time. The check can take a few minutes.
6. Windows shows an administrator prompt that names Windows PowerShell, to add the test certificate. Select **Yes**. This prompt comes after the download, so look at the PC again after a while. If the certificate is already on this PC, no prompt appears.
7. Wait until the installer says that the app is installed.
8. Start the app from the Start menu: **Live Local Translator**.

The download is about 1.5 GB for the CPU package. The installer also downloads the Windows frameworks that the app needs. Free disk space needed: about 4.5 GB for the CPU package. The CUDA package is not published yet; its download size and free space will be added here when it is.

The installer script is not signed. You can read it first at https://llt-docs.vercel.app/install.ps1.

### CPU or CUDA

**Only the CPU package is published today.** The first public test release is `1.1.2-cpu`. The CUDA package comes later. On a PC with a supported NVIDIA card, the installer still uses the CPU package for now and says that no CUDA package is published yet. Type `Y` to install.

When the CUDA package is published, the installer will suggest it only when the PC has a supported NVIDIA card and a new enough driver:

- Compute capability 7.5, 8.6, 8.9 or 12.0: GeForce GTX 16, RTX 20, RTX 30, RTX 40 or RTX 50 series.
- NVIDIA driver 580 or newer.

For every other PC, the installer suggests the CPU package. This includes PCs with an AMD or Intel graphics card. Both packages translate in the same way. CUDA is faster when the PC supports it.

When both packages are published, you can type `cpu` or `cuda` at the question to choose the other one. The installer shows the plan again for your choice. If you choose `cuda` on a PC without a supported card, the installer warns you that the app would use the CPU instead.

The version name is the release number plus the package type: the first public test release is `1.1.2-cpu`. Later releases, including the CUDA package when it is published, use the same form, for example `1.2.0-cpu` and `1.2.0-cuda`. Every uploaded build gets its own release number. **Settings > About** shows the version that is installed.

### The test certificate

Windows installs an app only when a trusted certificate signs it. Microsoft does not issue the certificate that signs this test app. So the installer adds the public part of that certificate to the **Trusted People** certificate store on this PC. Windows shows one administrator prompt for this step.

In plain words: this PC will then trust every package that is signed with that key. Only add this certificate if you test the free test version. Do not install it on a PC that belongs to somebody else, for example a work PC, without permission.

The app itself is installed with your normal user account, not as an administrator.

The certificate stays on this PC after the app is uninstalled and after the test version ends. If you stop testing, remove it (see [Uninstall](#uninstall)). Keep it only if you will install a test build again.

If you select **No** at the administrator prompt, the app and the certificate are not installed. The downloaded files stay in `%LOCALAPPDATA%\LiveLocalTranslator-setup`, so you can run the line again without a new download. To delete them, remove that folder.

### Update

To update to a newer test build, run the same line again. The installer keeps the package type that you have. For example, a PC with `1.1.2-cpu` gets the CPU package of the new release. Your settings, dictionary and models stay.

If you installed an earlier test build with a longer test line (for example a line that also set `LLT_VARIANT` or used a test address), you do not need that line again: the normal short line above updates the app. The installer reads the installed version from Windows, keeps the package type you have and replaces the older build.

When both packages are published, to switch the package type after the install, no question appears. The installer shows a line to paste. Paste that line to switch between the CPU and CUDA packages.

### Uninstall

1. Open **Settings > Apps > Installed apps**.
2. Select **Live Local Translator**, then select **Uninstall**.

Uninstalling removes the app and the data that the app kept for you: settings, the translation cache and any language models that you downloaded. A dictionary file that you selected from your own folder stays where you put it. The Windows frameworks stay installed.

The app also writes a few things outside its own data:

- the folder `%LOCALAPPDATA%\LiveLocalTranslator` (two caption host files for the browser add-on);
- the folder `%LOCALAPPDATA%\LiveLocalTranslator-setup` (the installer's downloads; it is normally removed after a successful install);
- the file `%LOCALAPPDATA%\llt-register.log`;
- three registry keys under `HKEY_CURRENT_USER`: `Software\Google\Chrome\NativeMessagingHosts\com.llt.tap`, `Software\Microsoft\Edge\NativeMessagingHosts\com.llt.tap` and `Software\Mozilla\NativeMessagingHosts\com.llt.tap`.

These items do not stop the app from being removed. To remove them too, after the uninstall:

If another copy of Live Local Translator is on this PC, skip steps 3 and 4.

3. Press Windows+R, type `%LOCALAPPDATA%` and press Enter. Delete the folders `LiveLocalTranslator` and `LiveLocalTranslator-setup` (if it is there), and the file `llt-register.log`.
4. Open a PowerShell window and run this line to delete the three registry keys:

   ```powershell
   Remove-Item 'HKCU:\Software\Google\Chrome\NativeMessagingHosts\com.llt.tap','HKCU:\Software\Microsoft\Edge\NativeMessagingHosts\com.llt.tap','HKCU:\Software\Mozilla\NativeMessagingHosts\com.llt.tap' -ErrorAction SilentlyContinue
   ```

To remove the test certificate too:

1. Press Windows+R, type `certlm.msc` and press Enter. Windows asks for administrator permission.
2. Open **Trusted People > Certificates**.
3. The window lists certificates by name. Find the certificate that is issued to LENOVO and open it.
4. Select the **Details** tab and find **Thumbprint**. Compare it with `24D44170B42D4237A71E0DA7B0E7B17C0F8C7829`. Only if it is the same certificate: close the window, right-click the certificate and select **Delete**.

The certificate stays on this PC after the uninstall and after the test version ends. If you stop testing, remove it. Keep it only if you will install a test build again.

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
