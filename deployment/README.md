# Shared-hosting deployment

## Build and upload

1. Run `bash tools/build_production.sh`.
2. Run `bash tools/package_web_release.sh`.
3. Back up the current live `public_html` directory and keep its release ZIP.
4. Upload the generated ZIP and extract its **contents** directly into `public_html`. The expected layout is `public_html/index.html`, `public_html/main.dart.js`, `public_html/assets/`, and `public_html/.htaccess`—not an extra nested folder.
5. Confirm hidden files are included so `.htaccess` reaches the document root.

The process is compatible with ordinary Apache hosting. If using cPanel, its File Manager is one possible upload/extract method, but it is not required.

## Hosting setup

- Point `auliasabril.com` and the preferred `www` behavior to the hosting account.
- Activate a valid SSL certificate and enable the host's HTTPS redirect.
- Confirm Apache permits the rewrite directives used by `.htaccess`.
- Test `/`, `/projects`, `/about`, `/contact`, and a direct `/projects/{slug}` URL. Refresh each route and confirm it does not return 404.
- Verify icons, project images, `robots.txt`, and `sitemap.xml` load over HTTPS.

## Cache and rollback

After an upload, clear the hosting/CDN cache if one exists and hard-refresh the browser. To roll back, clear the affected `public_html` files and restore the previous known-good release ZIP, including its `.htaccess`. Do not mix files from two releases.
