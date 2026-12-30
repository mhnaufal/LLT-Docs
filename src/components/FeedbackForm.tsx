import { useState, type ReactNode } from 'react';
import styles from './FeedbackForm.module.css';

// F-2: the form URLs live here, the only place they appear in the repository. The response Sheet link is never
// in the repository or on the site.
const FORM_LINK = 'https://forms.gle/bRtxLWwU9BxgsxRm9';
const FORM_EMBED =
  'https://docs.google.com/forms/d/e/1FAIpQLSeqw-mXAEVj_7Ll3i8JI6HZszwVIZ84NUNIVDPgvEOnoB4gZg/viewform?embedded=true';

// The iframe is created only after the click, so a visitor who only reads the page sends nothing to Google.
export default function FeedbackForm(): ReactNode {
  const [shown, setShown] = useState(false);
  return (
    <div className={styles.feedback}>
      <div className={styles.actions}>
        {!shown && (
          <button
            type="button"
            className="button button--primary button--lg"
            onClick={() => setShown(true)}
            aria-controls="feedback-form-frame"
            aria-expanded={shown}
          >
            Show the form
          </button>
        )}
        <a className={styles.link} href={FORM_LINK} target="_blank" rel="noopener noreferrer">
          Open the form in a new tab
        </a>
      </div>
      {shown ? (
        <div className={styles.frame}>
          <iframe
            id="feedback-form-frame"
            className={styles.iframe}
            src={FORM_EMBED}
            title="Suggestions and feedback form"
            loading="lazy"
          >
            Loading the form…
          </iframe>
        </div>
      ) : (
        <p className={styles.hint}>
          The form is loaded from Google only after you press <strong>Show the form</strong>. The link above
          always works, including with JavaScript off.
        </p>
      )}
    </div>
  );
}
