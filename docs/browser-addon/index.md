---
title: Install and use
sidebar_position: 1
description: Install LLT Caption Tap in Chrome, Edge or Firefox, and understand what it reads.
---

# LLT Caption Tap: install and use

**LLT Caption Tap** is a browser add-on. It takes the caption line that a video page is already showing and hands it to the app on the same computer. The app translates it and shows the result in its own overlay. With the app's Video view open, the add-on also hands over the video's transcript and lets the app control playback.

[Watch the 26-second trailer](https://www.youtube.com/watch?v=4RE7eiwabPs) on YouTube.

## What it does

- On **YouTube**, it reads the caption line that the player shows.
- On **any other site**, it reads the page's own HTML5 `<track>` subtitle cues, or the visible caption line painted by the page's video player (for example Kaltura, Video.js, JW Player, Shaka or Plyr). It reads the painted caption line with the Video view open or closed.
- It sends the caption line and the page address to the app through the browser's native messaging channel. The caption line is sent from every tab and frame, with the Video view open or closed.
- With the **Video view** open, the add-on reads the video in every open tab, so the view can show the one you play. Only the data of the tab shown in the Video view (transcript, title, playback state) goes to the app. The add-on can also request the page's own caption file again from the same address the page loaded it from, and it carries out the app's play, pause, seek and speed requests.

## What it does not do

- No server, no analytics, no cookies. Its only network request is for the page's own caption file, from the same address the page loaded it from, while the Video view is open.
- No account.
- No reading of comments, history or form fields. The video title is read only while the Video view is open.
- With the Video view closed, it reads no transcript and presses no new page control. For up to 2 minutes after the view closes it may put back a captions button it had changed.

## Requirements

- The app installed on the same computer. [Install the free test version](../app/install.md#install-the-free-test-version). The add-on is an optional helper: without the app, it stays idle and silent.
- A video page with subtitles: YouTube with captions on, any HTML5 video with a `<track>`, or a page whose video player paints captions (for example Kaltura, Video.js, JW Player, Shaka or Plyr).

## Install

| Browser | Store |
| --- | --- |
| Chrome | [Chrome Web Store](https://chromewebstore.google.com/detail/epbohohaglajnjkhajhjoagafkbodnln) |
| Microsoft Edge | [Microsoft Edge Add-ons](https://microsoftedge.microsoft.com/addons/detail/gdfkcnbkfmmjccemjalkgnochflidblp) |
| Firefox | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/llt-caption-tap/) |

There is nothing to configure in the add-on. The app registers its native host itself on its first start; the browser connects to that host.

## Use it

1. Install the add-on.
2. Open a video page and turn subtitles on.
3. In the app, select the browser add-on as the Live source.
4. The app translates each new caption line and updates the overlay.

For the **Video view**, press the **Video** button in the app window and play a captioned video in the browser. The whole transcript appears in the app with a translation under each line, and the app's controls play, pause, seek and change the speed of the shown video.

## If the add-on installed but nothing arrives

- Open the browser console and play the video. The first caption produces one warning that starts with `llt:` when the app is not installed or the native host is not registered. That warning is the normal state without the app.
- Confirm the app is installed on the same computer, and restart the browser after the app's first run.
- See [Troubleshooting](../troubleshooting.md).

## Privacy

The caption text, and while the Video view is open the transcript and playback data, go from the page to the app on your own machine and nowhere else. The policy is at [the LLT Caption Tap privacy policy](./privacy-policy.md).
