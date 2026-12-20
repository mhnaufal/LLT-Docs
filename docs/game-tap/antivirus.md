---
title: Antivirus and false positives
sidebar_position: 4
description: Why Windows Defender flags the injector and what to do when it does.
---

# Antivirus and false positives

## Why it happens

The companion binaries are **not code-signed** yet. An injector opens another process, writes a DLL path into it and starts a thread there. That is exactly what malware does, so Windows Defender, SmartScreen and other scanners can flag or quarantine `llt-inject.exe` or a tap DLL.

A typical result on [VirusTotal](https://www.virustotal.com/) is 1 detection out of 60 or more engines. For example:

- Microsoft: `Trojan:Win32/Wacatac.B!ml`. The `!ml` suffix means a machine-learning guess, not a known virus family.
- SecureAge: `Malicious`. A single-engine verdict with no evidence.

These are false positives. The source code of every binary is in the [companion repository](https://github.com/mhnaufal/LLT-Game-Injection).

## What to do

1. **Report the false positive to Microsoft.** Use the [Microsoft Security Intelligence file submission](https://www.microsoft.com/en-us/wdsi/filesubmission). Choose **Software developer**, then **Incorrectly detected**. Give the SHA-256 of the file and the VirusTotal link.
2. **Report it to other vendors** that flagged the file, for example SecureAge.
3. **Check the file hash.** Compare the SHA-256 of your file with the `.zip.sha256` file in the release.
4. **Restore the file if Defender removed it.** Defender can delete `llt-inject.exe` from the folder. Restore it from the zip after the report.
5. **As a last resort**, add a folder exclusion for the folder that you unpacked the companion into. Never exclude the whole drive.

## When a signature arrives

Code signing reduces these warnings over time. Until then, the honest status is: the companion is a tool for a machine that already trusts it.
