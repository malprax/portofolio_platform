# Deployment Guide

Deployment belongs to Phase 5 and has not been performed.

## Production configuration

The public runtime configuration is in `lib/app/core/config/site_config.dart`. Build with `SITE_BASE_URL`, `CONTACT_PHONE`, and `CONTACT_WHATSAPP` as needed. Never embed private API keys in Flutter Web builds or commit `.env` files.

Analytics is disabled by default. Select a provider, implement `AnalyticsAdapter`, keep its server-side secret outside the client, and build with `ANALYTICS_ENABLED=true`. `ANALYTICS_ENDPOINT` is only a public endpoint location; no network adapter is selected yet.

The contact form currently uses a working `mailto:` fallback. To submit directly, select a form backend, implement `ContactEndpointAdapter`, configure `CONTACT_ENDPOINT`, add abuse protection on the server, and retain the email fallback.

## Build

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release --dart-define=SITE_BASE_URL=https://your-final-domain.example
```

Before deploying, update the static URLs in `web/index.html`, `web/robots.txt`, and `web/sitemap.xml` to the same confirmed domain. Configure the host to serve `index.html` for Flutter routes such as `/projects/:slug`, while serving `robots.txt` and `sitemap.xml` directly.

## Live verification

Verify HTTPS, canonical URLs, every public route and project slug, 404/SPA rewrites, social-card previews, keyboard navigation, mobile layouts, form fallback, analytics consent/provider behavior, cache headers, and compressed WebP delivery.
