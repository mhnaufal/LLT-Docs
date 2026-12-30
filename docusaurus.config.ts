import type * as Preset from '@docusaurus/preset-classic';
import type { Config } from '@docusaurus/types';
import { themes as prismThemes } from 'prism-react-renderer';

// Hosted on Vercel at the domain root: https://llt-docs.vercel.app/
// The GitHub Pages project site (…github.io/LLT-Docs/) is not used, so baseUrl is "/".
const config: Config = {
  title: 'Live Local Translator',
  tagline: 'Translate the text on your screen, offline, in an overlay.',
  favicon: 'img/logo.png',

  url: 'https://llt-docs.vercel.app',
  baseUrl: '/',
  organizationName: 'mhnaufal',
  projectName: 'LLT-Docs',
  trailingSlash: false,

  onBrokenLinks: 'throw',
  onBrokenAnchors: 'warn',

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  presets: [
    [
      'classic',
      {
        docs: {
          sidebarPath: './sidebars.ts',
          editUrl: 'https://github.com/mhnaufal/LLT-Docs/tree/main/',
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
      } satisfies Preset.Options,
    ],
  ],

  themes: [
    [
      '@easyops-cn/docusaurus-search-local',
      {
        hashed: true,
        indexBlog: false,
        highlightSearchTermsOnTargetPage: true,
        explicitSearchResultPath: true,
      },
    ],
  ],

  themeConfig: {
    image: 'img/logo.png',
    colorMode: {
      defaultMode: 'dark',
      respectPrefersColorScheme: true,
    },
    navbar: {
      title: 'Live Local Translator',
      logo: {
        alt: 'Live Local Translator',
        src: 'img/logo.png',
      },
      items: [
        {
          type: 'docSidebar',
          sidebarId: 'docs',
          position: 'left',
          label: 'User guide',
        },
        {
          to: '/docs/game-tap/',
          label: 'Game tap',
          position: 'left',
        },
        {
          to: '/docs/browser-addon/',
          label: 'Browser add-on',
          position: 'left',
        },
        {
          href: 'https://github.com/mhnaufal/LLT-Game-Injection',
          label: 'Game Injection on GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'dark',
      links: [
        {
          title: 'Guide',
          items: [
            { label: 'Getting started', to: '/docs/' },
            { label: 'The app', to: '/docs/app/install' },
            { label: 'Game tap', to: '/docs/game-tap/' },
            { label: 'Browser add-on', to: '/docs/browser-addon/' },
          ],
        },
        {
          title: 'Help',
          items: [
            { label: 'Troubleshooting', to: '/docs/troubleshooting' },
            { label: 'FAQ', to: '/docs/faq' },
            { label: 'Feedback', to: '/docs/feedback' },
            { label: 'Privacy', to: '/docs/privacy' },
          ],
        },
        {
          title: 'Source',
          items: [
            { label: 'LLT-Game-Injection', href: 'https://github.com/mhnaufal/LLT-Game-Injection' },
            { label: 'LLT-Docs', href: 'https://github.com/mhnaufal/LLT-Docs' },
            { label: 'Support email', href: 'mailto:mhnpratama@gmail.com' },
          ],
        },
      ],
      copyright: `Licensed under MIT. Built with Docusaurus.`,
    },
    prism: {
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
      additionalLanguages: ['powershell', 'json', 'bash'],
    },
  } satisfies Preset.ThemeConfig,
};

export default config;
