# Release Checklist

## Phase 4 quality gate

- [x] Five projects load from JSON and routes use their slugs.
- [x] Categories, nine-field search, featured, and related logic are dynamic.
- [x] Loading, empty search, data error/retry, and project-not-found states exist.
- [x] Contact validation, duplicate prevention, progress, success, recoverable error, analytics, and direct-email fallback exist.
- [x] Analytics can be disabled and adapter failures cannot break UI.
- [x] Static/runtime SEO, OpenGraph, Twitter cards, manifest, icons, robots, and sitemap exist.
- [x] Project images use WebP and thumbnail/hero/gallery/architecture fallbacks are covered.
- [x] `dart format --set-exit-if-changed .` passes.
- [x] `flutter analyze` passes.
- [x] `flutter test` passes (28 tests).
- [x] `flutter build web --release` passes.
- [x] Desktop, tablet, and mobile browser QA shows no overflow or console errors.

## Phase 5 prerequisites

- [ ] Confirm ownership and final value of `SITE_BASE_URL`.
- [ ] Make static metadata, robots, and sitemap use that domain.
- [ ] Select hosting and configure SPA rewrites plus HTTPS.
- [ ] Select analytics provider/consent policy or explicitly keep analytics disabled.
- [ ] Select contact backend or explicitly retain the email fallback.
- [ ] Add only public phone/WhatsApp values.
- [ ] Verify live social previews, indexing, accessibility, performance, and telemetry.
- [ ] Obtain explicit approval before deployment.
