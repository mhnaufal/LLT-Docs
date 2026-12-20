# LLT Docs

User documentation for **Live Local Translator**, its browser add-on **LLT Caption Tap**, and the game tap companion
**LLT Game Injection**. Built with Docusaurus 3 and published to GitHub Pages.

The site is live at <https://mhnaufal.github.io/LLT-Docs/>.

## Read the guide

| Section | Path |
| --- | --- |
| Getting started | `docs/intro.md` |
| The app: install, modes, languages, settings | `docs/app/` |
| Game tap | `docs/game-tap/` |
| Browser add-on | `docs/browser-addon/` |
| Troubleshooting, FAQ, privacy, licence | `docs/troubleshooting.md`, `docs/faq.md`, `docs/privacy.md`, `docs/licence.md` |

## Run the site locally

Node.js 20 or newer is needed.

```powershell
npm install
npm start
```

The dev server opens at <http://localhost:3000/LLT-Docs/>.

Build and serve the production output:

```powershell
npm run build
npm run serve
```

## Publish

Pushing to `main` runs `.github/workflows/deploy.yml`. The workflow builds the site and deploys it to GitHub Pages.

For the first deploy, set the repository setting **Settings → Pages → Source** to **GitHub Actions**.

## Working on the text

- One idea per sentence. Keep sentences short.
- Use one term for one thing: **region**, **Live**, **overlay**, **companion**.
- State conditions first: "If the check prints `MISSING`, unpack the archive again."
- Do not promise features that are not released. Use "release pending" or "not announced yet".
- The store privacy policy for the add-on is hosted outside this site. Do not move it without updating the store listings.

## Licence

MIT
