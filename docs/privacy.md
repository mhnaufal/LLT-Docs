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

## LLT Caption Tap (browser add-on)

| Question | Answer |
| --- | --- |
| What does the add-on read? | The caption line that the page is showing: YouTube caption nodes, or the page's own HTML5 `<track>` cues |
| Where does that text go? | To the app on the same computer, through the browser's native messaging channel |
| Does the add-on make network requests? | No. There is no server, no analytics and no cookies |
| Does the add-on store anything? | No. It uses no storage API and no cookies |

The full policy is on its own page: [the LLT Caption Tap privacy policy](https://mhnaufal.vercel.app/privacy/llt-caption-tap).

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
