import type { ReactNode } from 'react';
import { useLocation } from '@docusaurus/router';
import { Analytics } from '@vercel/analytics/react';

// Vercel Web Analytics. Cookieless and aggregate only: no identifiers, no cross-site tracking.
// The React component counts a page view per route, so a Docusaurus client-side navigation is counted too.
// It does nothing in development (`mode: auto`): `npm start` logs to the console and sends nothing.
export default function Root({ children }: { children: ReactNode }): ReactNode {
  const { pathname } = useLocation();
  return (
    <>
      {children}
      <Analytics route={pathname} />
    </>
  );
}
