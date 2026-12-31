---
title: Privacy
sidebar_position: 7
description: What each part handles, what it never sends, and where the data stays.
---

# Privacy

The three parts handle data in the same way: on your computer only. There is no account, no telemetry and no cloud call.

## The app

| Question | Answer |
| --- | --- |
| Does the app send my text anywhere? | No |
| Does the app send usage data? | No. There is no telemetry |
| Does the app touch the network at all? | Yes, in one case only: a language pair that you ask for is downloaded once and its hash is checked |
| Is the recognised text written to a log? | No. Release builds do not log recognised text |
| What is written to a log? | Geometry, counts and timings |

## The free test version installer

The one-line installer on the [install page](./app/install.md#install-the-free-test-version) downloads the script and a small file with the current version (`latest.json`) from this documentation site. It downloads the app package and the Windows frameworks from a file host, Cloudflare R2.

These are ordinary file downloads. The requests carry the same information as any download, such as your IP address and the user agent of the download tool. The script sends no other data about you: no usage data, no account and no device identifier. The files are checked on your PC (size and SHA-256).

## LLT Caption Tap (browser add-on)

| Question | Answer |
| --- | --- |
| What does the add-on read? | The caption line that the page is showing: YouTube caption nodes, the page's own HTML5 `<track>` cues, or the visible caption line painted by the page's video player (for example Kaltura, Video.js, JW Player, Shaka or Plyr). While the Video view is open it reads the video in every open tab: the transcript, title, playback position, duration, speed, paused and advert state, and the page address. Only the data of the tab shown in the Video view goes to the app. The caption line is read from every tab and frame, with the Video view open or closed |
| Where does that text go? | To the app on the same computer, through the browser's native messaging channel |
| Does the add-on make network requests? | Only while the Video view is open: it can request the page's own caption file again from the same address the page loaded it from. No server, no analytics and no cookies |
| Does the add-on store anything? | No persistent storage and no cookies. While it changes a captions control it keeps a short note of your caption setting in the tab's session storage, and removes it once the control is put back. With the Video view closed it only notes caption-file addresses in the page's memory |

The full policy is on its own page: [the LLT Caption Tap privacy policy](./browser-addon/privacy-policy.md).

## LLT Game Injection (game tap)

| Question | Answer |
| --- | --- |
| Does the companion make network requests? | No. It talks to the app over a local named pipe |
| Does the companion have an installer or a service? | No. You run it by hand from one folder |
| Does the companion change game files? | No for the tap itself. The optional UE4SS route for Unreal games places a mod folder in the game directory |
| What does the companion write? | A capture file and a log file, in your Documents folder, only when you use it |

## This documentation website

This site uses **Vercel Web Analytics**. It counts page views in aggregate and uses no cookies and no identifiers. It does not track you across other sites. The app, the add-on and the game tap have no telemetry of any kind; this applies to the website only.

The [feedback page](./feedback.md) has an optional form. It is a Google Form, so it runs on Google's servers. The form is not loaded until you press **Show the form**; if you do not press it, this page sends nothing to Google. If you send an answer, Google stores it in a private Google Sheet that only the developer can open, and the developer gets an email notification. The form does not require an account and does not collect your email address; the email field is optional and only used to reply. The app itself still sends nothing: this applies to the website only.

## Support and contact

Write to [mhnpratama@gmail.com](mailto:mhnpratama@gmail.com).
