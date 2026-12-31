---
title: LLT Caption Tap privacy policy
sidebar_position: 2
description: What the LLT Caption Tap browser add-on reads, where the text goes, and what it does not do.
---

# LLT Caption Tap privacy policy

_Last updated: 2026-12-30_

LLT Caption Tap is a browser extension that reads the subtitle line a video page is already showing and passes that
text to the **Live Local Translator** desktop application running on the same computer. It exists so the app can
translate the line and display the translation in its own window or overlay. While the app's Video view is open, the
extension also reads the video's transcript and playback information described below.

## What the extension handles

- **The subtitle text currently displayed on the page.** It is read from the page you already have open, and only
  while that page is showing subtitles: YouTube's on-screen caption line, or, on any other site, the caption text the
  page draws itself — its own HTML5 subtitle track, or the caption line painted by its video player (for example
  Kaltura, Video.js, JW Player, Shaka or Plyr), visible on screen only. A page with no subtitles has nothing read
  from it.
- **The page address**, so the app can tell which video the line belongs to.
- **While the Video view is open in the app:** the video's whole transcript, its title, its playback position,
  duration and speed, whether it is paused, and whether an advert is playing. While the Video view is open, the
  extension reads the video in every open tab, so the view can show the one you play; only the video data (transcript,
  title, playback state) of the tab shown in the Video view (the tab that owns the view) is sent to the app, and the
  other tabs' video.js messages are dropped. The caption line read by captions.js is separate: it is sent from every
  tab and frame, with the Video view open or closed. To read the transcript, the extension
  can request the caption file that the page already uses again, from the same address the page itself loaded it
  from; a caption file is often on another domain than the page, such as a CDN. To make the captions load, it can
  press the page's captions control and put it back afterwards: on YouTube that is YouTube's own captions button,
  and it can also open and close YouTube's "Show transcript" panel; on other sites it is a control that looks like
  the captions button (for example the page's CC control). While a control is changed it keeps a short note of your
  caption setting in the tab's session storage. It plays, pauses, seeks and changes the speed of the video only when
  you ask for that in the app.
- **While the Video view is closed:** video.js reads no video text and presses no new control. For a short time
  after the view closes (at most 2 minutes) it may still put back a captions button that it had changed while the
  view was open, until the button shows your own captions setting again. It only notes, in the page's memory, the
  addresses of caption files that the page loads; those addresses are not sent anywhere and are gone when the page
  closes.
- **Nothing else.** No comments, watch history, form fields or other page content.

## Where that text goes

Only to the desktop application on the same computer, through the browser's native messaging channel and a local
named pipe. It is **not** sent to us, to any other server, or to any third party. The extension makes no network
requests of its own, except that, while the Video view is open, it can request the page's own caption file again
from the same address the page itself loaded it from; that file is used only to read the transcript.

## What we do not do

- No account, sign-in or identifiers.
- No analytics, telemetry, crash reporting or advertising.
- No cookies set by the extension; no reading of cookies.
- No collection of browsing history, form data, passwords, comments or any other page content beyond what is listed
  above.
- No sale or sharing of data with anyone.
- No remote code: everything the extension runs is in the package you installed.

## Retention

The extension itself stores nothing. Lines are handed over and forgotten; the only note it keeps is the caption
setting in the tab's session storage, which is removed once the control is put back. The only other copy that
persists is whatever the desktop app keeps locally for its own history and settings, which stays on your computer.

## Your control

You can remove the extension at any time from your browser's extensions page; nothing else needs to be undone. The
desktop application continues to work using screen recognition, which is what it does when no helper is installed.
Closing the Video view in the app stops the transcript and playback reading.

## Firefox-specific declaration

The Firefox add-on declares data collection permissions as `websiteContent`: the caption text, the transcript and
the playback state are read from the page and handed to the local application. They never leave the device.

## Contact

Muhammad Naufal Pratama — mhnpratama@gmail.com
