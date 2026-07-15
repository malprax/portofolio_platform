// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:html' as html;

void applySeoToDocument({
  required String title,
  required String description,
  required String canonicalUrl,
  required String imageUrl,
  required String type,
}) {
  html.document.title = title;
  _meta('name', 'description', description);
  _meta('property', 'og:title', title);
  _meta('property', 'og:description', description);
  _meta('property', 'og:url', canonicalUrl);
  _meta('property', 'og:image', imageUrl);
  _meta('property', 'og:type', type);
  _meta('property', 'og:site_name', 'Aulia Sabril Academic Portfolio');
  _meta('property', 'og:locale', 'en_US');
  _meta('name', 'twitter:card', 'summary_large_image');
  _meta('name', 'twitter:title', title);
  _meta('name', 'twitter:description', description);
  _meta('name', 'twitter:image', imageUrl);
  _meta('name', 'twitter:image:alt', 'Aulia Sabril Academic Portfolio');

  final canonical =
      html.document.head?.querySelector('link[rel="canonical"]') ??
      (html.LinkElement()..rel = 'canonical');
  canonical.setAttribute('href', canonicalUrl);
  if (canonical.parent == null) html.document.head?.append(canonical);
}

void _meta(String attribute, String key, String content) {
  final selector = 'meta[$attribute="$key"]';
  final element =
      html.document.head?.querySelector(selector) ??
      (html.MetaElement()..setAttribute(attribute, key));
  element.setAttribute('content', content);
  if (element.parent == null) html.document.head?.append(element);
}
