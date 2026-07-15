# Aulia Sabril Academic Portfolio

Responsive Flutter academic and professional portfolio for research, teaching, software engineering, Flutter, AI, IoT, and robotics work. Project and academic content are loaded from JSON through provider/repository boundaries.

## Development

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter build web --release
```

Production configuration uses compile-time defines. Values that are not configured remain safely disabled:

```bash
flutter build web --release \
  --dart-define=SITE_BASE_URL=https://auliasabril.com \
  --dart-define=ANALYTICS_ENABLED=false \
  --dart-define=CONTACT_PHONE=628123456789 \
  --dart-define=CONTACT_WHATSAPP=628123456789
```

`SITE_BASE_URL` defaults to the confirmed production domain `https://auliasabril.com`. Do not put provider secrets in `--dart-define`: Flutter Web values are public. Analytics and a direct contact endpoint intentionally require a selected provider/adapter; until then analytics is disabled and the form opens a prefilled email client without claiming that a message was sent.

## Roadmap status

- ✅ Phase 1 — Foundation and UI
- ✅ Phase 2 — Project Detail
- ✅ Phase 3 — Dynamic Project Data
- ✅ Phase 4 — Production Readiness (all account-independent work)
- ⬜ Phase 5 — Deployment and Custom Domain

## Developer documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)
- [Deployment](docs/DEPLOYMENT.md)
- [Testing Guide](docs/TESTING_GUIDE.md)
- [Release Checklist](docs/RELEASE_CHECKLIST.md)
- [Developer Handbook](docs/DEVELOPER_HANDBOOK.md)
- [Coding Standards](docs/CODING_STANDARDS.md)
# Academic content

See [Academic Content Guide](docs/ACADEMIC_CONTENT_GUIDE.md) for the local JSON schemas, validation workflow, and future PocketBase mapping.
