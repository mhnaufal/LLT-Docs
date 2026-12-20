---
title: Install and use
sidebar_position: 1
description: Install LLT Caption Tap in Chrome, Edge or Firefox, and understand what it reads.
---

# LLT Caption Tap: install and use

**LLT Caption Tap** is a browser add-on. It takes the caption line that a video page is already showing and hands it to the app on the same computer. The app translates it and shows the result in its own overlay.

## What it does

- On **YouTube**, it reads the caption line that the player shows.
- On **any other site**, it reads the page's own HTML5 `<track>` subtitle cues. That is the same text the page loaded for its own captions.
- It sends that one string, and the page address, to the app through the browser's native messaging channel.

## What it does not do

- No network requests. There is no server.
- No account, no analytics, no cookies.
- No reading of comments, titles, history or form fields.

## Requirements

- The app installed on the same computer. The add-on is an optional helper: without the app, it stays idle and silent.
- A video page with subtitles: YouTube with captions on, or any HTML5 video with a `<track>`.

## Install

| Browser | Store |
| --- | --- |
| Chrome | [Chrome Web Store](https://chromewebstore.google.com/detail/epbohohaglajnkhajhoagafkbodnln) |
| Microsoft Edge | [Microsoft Edge Add-ons](https://microsoftedge.microsoft.com/addons/detail/gdfkcnbkfmmjccemjalkgnochflidblp) |
| Firefox | [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/llt-caption-tap/) |

There is nothing to configure in the add-on. The app's installer registers the native host that the browser connects to.

## Use it

1. Install the add-on.
2. Open a video page and turn subtitles on.
3. In the app, select the browser add-on as the Live source.
4. The app translates each new caption line and updates the overlay.

## If the add-on installed but nothing arrives

- Open the browser console and play the video. The first caption produces one warning that starts with `llt:` when the app is not installed or the native host is not registered. That warning is the normal state without the app.
- Confirm the app is installed on the same computer, and restart the browser after the app's first run.
- See [Troubleshooting](../troubleshooting.md).

## Privacy

The caption text goes from the page to the app on your own machine and nowhere else. The policy is at [the LLT Caption Tap privacy policy](https://mhnaufal.vercel.app/privacy/llt-caption-tap).
