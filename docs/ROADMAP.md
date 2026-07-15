# Portfolio Platform Roadmap

## Phase 1 — Foundation and UI ✅

Flutter foundation, routing, responsive design system, navigation, Home, About, Projects, and Contact presentation.

## Phase 2 — Project Detail ✅

Slug-based project details, overview, gallery, technology and architecture presentation, statistics, timeline, related projects, and navigation.

## Phase 3 — Dynamic Project Data ✅

JSON provider/repository flow, five real projects, dynamic categories, nine-field search, featured/related selection, and data-driven WebP assets with fallbacks.

## Phase 4 — Production Readiness ✅

Completed account-independent scope:

- centralized public site/contact configuration;
- static and runtime route SEO, OpenGraph, Twitter cards, canonical URL, robots, sitemap, favicon, manifest, and theme color;
- testable, disabled-by-default analytics boundary with failure isolation and required interaction events;
- validated contact form with duplicate prevention, loading/success/recoverable error states, and honest email fallback;
- loading, empty, not-found, error, and retry states for project surfaces;
- WebP project assets, responsive visual QA, keyboard focus, semantics, labels, and image fallbacks;
- unit/widget/integration coverage and production documentation.

External activation remaining (does not invalidate Phase 4 implementation):

- confirm the production domain and regenerate static canonical/robots/sitemap values if it differs from `https://malprax.com`;
- choose and implement an `AnalyticsAdapter`, then enable analytics;
- optionally choose a form backend and implement `ContactEndpointAdapter`;
- supply real phone/WhatsApp values only when they should be public.

## Phase 5 — Deployment and Custom Domain ⬜

Choose hosting, confirm the custom domain, configure HTTPS/DNS and SPA rewrites, connect production provider credentials outside source control, run the release checklist, deploy, and validate live SEO/social previews and analytics delivery.
