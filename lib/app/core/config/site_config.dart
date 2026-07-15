class SiteConfig {
  SiteConfig._();

  static const siteName = 'Aulia Sabril Portfolio';
  static const defaultTitle =
      'Aulia Sabril — Lecturer, Software Engineer, and Applied Researcher';
  static const defaultDescription =
      'Academic and professional portfolio of Aulia Sabril, featuring applied '
      'research, software engineering, teaching, Flutter, AI, robotics, and IoT.';

  /// Override for production builds with `--dart-define=SITE_BASE_URL=...`.
  static const baseUrl = String.fromEnvironment(
    'SITE_BASE_URL',
    defaultValue: 'https://auliasabril.com',
  );
  static const openGraphImagePath = '/icons/Icon-512.png';
  static const email = 'kingmalprax@gmail.com';
  static const phone = String.fromEnvironment('CONTACT_PHONE');
  static const whatsapp = String.fromEnvironment('CONTACT_WHATSAPP');
  static const github = 'https://github.com/malprax';
  static const linkedin = 'https://www.linkedin.com/in/aulia-sabril-7887a2337';
  static const googleScholar =
      'https://scholar.google.com/scholar?q=Aulia+Sabril';
  static const companyName = 'Malprax';
  static const companyWebsite = 'https://auliasabril.com';
  static const careerStartYear = 2012;

  static const analyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
  static const analyticsEndpoint = String.fromEnvironment('ANALYTICS_ENDPOINT');
  static const contactEndpoint = String.fromEnvironment('CONTACT_ENDPOINT');

  static String absoluteUrl(String path) {
    final normalizedBase = baseUrl.replaceFirst(RegExp(r'/$'), '');
    if (path.isEmpty || path == '/') return '$normalizedBase/';
    return '$normalizedBase/${path.replaceFirst(RegExp(r'^/'), '')}';
  }

  static String get openGraphImageUrl => absoluteUrl(openGraphImagePath);
}
