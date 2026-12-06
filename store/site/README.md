# LifeReel legal & support site

Static pages the app links to (`lib/src/services/legal_links.dart`):

| Page | EN | TR |
|------|----|----|
| Privacy Policy | `/privacy.html` | `/tr/privacy.html` |
| Terms of Use | `/terms.html` | `/tr/terms.html` |
| Support | `/support.html` | `/tr/support.html` |

## Before publishing
Replace every placeholder in all `.html` files:

- `[COMPANY_LEGAL_NAME]` — full legal company name (same as the App Store / Play seller name)
- `[COMPANY_ADDRESS]` — registered address
- `[SUPPORT_EMAIL]` — support address (also used for KVKK/GDPR requests)
- `[EFFECTIVE_DATE]` — e.g. 15 December 2026 / 15 Aralık 2026
- `[YEAR]` — 2026

Have a lawyer review the privacy policy and terms (KVKK, GDPR, consumer law) before launch.

## Hosting
Any static host works (GitHub Pages, Cloudflare Pages, Netlify, your own server).
The app defaults to `https://lifereel.turtek.com.tr`; if you host elsewhere, build with
`--dart-define=LEGAL_BASE_URL=https://your-host/path` (no trailing slash).

Use the same URLs in App Store Connect (Privacy Policy URL, Support URL) and Play Console
(Privacy policy, Website).
