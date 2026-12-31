import clsx from 'clsx';
import type { ReactNode } from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import Heading from '@theme/Heading';
import styles from './index.module.css';

type Feature = {
  title: string;
  to: string;
  text: string;
};

const features: Feature[] = [
  {
    title: 'The app',
    to: '/docs/app/install',
    text: 'Snip, paste, open a file, type, or watch a region live. Offline OCR and offline translation, shown in its own on-top overlay. Free test version available now.',
  },
  {
    title: 'Browser add-on',
    to: '/docs/browser-addon/',
    text: 'LLT Caption Tap hands the caption line a video page is already showing to the app. YouTube captions and any HTML5 subtitle track. Nothing leaves your device.',
  },
  {
    title: 'Game tap',
    to: '/docs/game-tap/',
    text: 'LLT Game Injection reads the text a Unity or Unreal game is displaying and passes it to the app over a local pipe. Single-player games only.',
  },
];

function FeatureCard({ title, to, text }: Feature) {
  return (
    <div className={clsx('col col--4')}>
      <div className={styles.card}>
        <Heading as="h3">{title}</Heading>
        <p>{text}</p>
        <Link className="button button--secondary" to={to}>
          Open the guide
        </Link>
      </div>
    </div>
  );
}

export default function Home(): ReactNode {
  return (
    <Layout title="User documentation" description="User documentation for Live Local Translator, LLT Caption Tap and LLT Game Injection.">
      <header className={clsx('hero hero--primary', styles.heroBanner)}>
        <div className="container">
          <Heading as="h1" className="hero__title">
            Live Local Translator
          </Heading>
          <p className="hero__subtitle">Translate the text on your screen, offline, in an overlay.</p>
          <div className={styles.buttons}>
            <Link className="button button--secondary button--lg" to="/docs/">
              Start here
            </Link>
          </div>
        </div>
      </header>
      <main className="container margin-vert--lg">
        <div className="row">
          {features.map((feature) => (
            <FeatureCard key={feature.title} {...feature} />
          ))}
        </div>
      </main>
    </Layout>
  );
}
