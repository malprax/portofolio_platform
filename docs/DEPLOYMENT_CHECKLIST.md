# Production Deployment Checklist

## Before upload

- [ ] Production domain `auliasabril.com` is confirmed and controlled.
- [ ] Production build checks pass.
- [ ] Custom favicon is visually verified.
- [ ] OpenGraph image is visually verified.
- [ ] No placeholder or previous production domains remain.
- [ ] Release ZIP is generated and its checksum recorded.

## Hosting

- [ ] Domain DNS points to the intended hosting account.
- [ ] Release contents are extracted directly into `public_html`.
- [ ] `.htaccess` is uploaded to `public_html`.
- [ ] SSL certificate is active.
- [ ] HTTP redirects to HTTPS.

## Live checks

- [ ] Homepage loads.
- [ ] Projects loads.
- [ ] About loads.
- [ ] Contact loads.
- [ ] A direct project-detail URL loads.
- [ ] Refreshing a Flutter route does not return 404.
- [ ] Images and academic/project JSON assets load.
- [ ] Custom favicon appears.
- [ ] Contact email fallback opens the expected email client.
- [ ] Mobile layout has no overflow.
- [ ] Browser console has no errors.
- [ ] `/robots.txt` loads and references the production sitemap.
- [ ] `/sitemap.xml` loads and contains production URLs.

## External validation

- [ ] OpenGraph preview is validated against the live HTTPS URL.
- [ ] Search-engine indexing is requested after live verification.
- [ ] Lighthouse is run for mobile and desktop.
- [ ] Analytics remains disabled until a real provider and consent policy are approved.

## Rollback

- [ ] Previous release ZIP is retained.
- [ ] Previous `public_html` contents can be restored without mixing releases.
