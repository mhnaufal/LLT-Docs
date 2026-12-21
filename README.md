# LLT Docs

User documentation for **Live Local Translator**, its browser add-on **LLT Caption Tap**, and the game tap companion
**LLT Game Injection**. Built with Docusaurus 3 and hosted on Vercel.

The site is live at <https://llt-docs.vercel.app/>.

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

The dev server opens at <http://localhost:3000/>.

Build and serve the production output:

```powershell
npm run build
npm run serve
```

## Publish

Vercel hosts the site. A push to `main` starts a new Vercel deployment with no extra step.

Vercel needs these project settings: framework preset **Docusaurus**, build command `npm run build`, output
directory `build`, install command `npm ci`.

The `baseUrl` in `docusaurus.config.ts` is `/` because the site sits at the domain root. If the site ever moves to a
sub-path, change `baseUrl` and `url` together.

`.github/workflows/build.yml` runs `npm ci` and `npm run build` on every push and pull request. It checks the build
only; it does not deploy.

Page views are counted by Vercel Web Analytics (`@vercel/analytics`, injected in `src/theme/Root.tsx` with the
current route). The site uses no cookies. Turn the feature on in the Vercel project under **Analytics**.

## Working on the text

- One idea per sentence. Keep sentences short.
- Use one term for one thing: **region**, **Live**, **overlay**, **companion**.
- State conditions first: "If the check prints `MISSING`, unpack the archive again."
- Do not promise features that are not released. Use "release pending" or "not announced yet".
- The store privacy policy for the add-on is hosted outside this site. Do not move it without updating the store listings.

## Licence

MIT
