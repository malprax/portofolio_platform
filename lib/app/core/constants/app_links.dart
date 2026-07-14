class AppLinks {
  AppLinks._();

  // ==========================================================
  // PERSONAL
  // ==========================================================

  static const fullName = 'Aulia Sabril';

  static const email = 'your@email.com';

  static const phone = '+628xxxxxxxxxx';

  static const whatsapp = '+628xxxxxxxxxx';

  static const location = 'Makassar, Indonesia';

  // ==========================================================
  // WEBSITE
  // ==========================================================

  static const website = 'https://yourwebsite.com';

  static const portfolio = website;

  static const blog = '$website/blog';

  // ==========================================================
  // SOCIAL
  // ==========================================================

  static const github = 'https://github.com/malprax';

  static const linkedin = 'https://www.linkedin.com/in/auliasabril';

  static const x = 'https://x.com/username';

  static const instagram = 'https://instagram.com/username';

  static const youtube = 'https://youtube.com/@username';

  static const facebook = 'https://facebook.com/username';

  static const medium = 'https://medium.com/@username';

  // ==========================================================
  // DOCUMENTS
  // ==========================================================

  static const cv = '$website/files/cv.pdf';

  static const resume = cv;

  // ==========================================================
  // COMPANY
  // ==========================================================

  static const company = 'Malprax';

  static const companyWebsite = 'https://malprax.com';

  // ==========================================================
  // CONTACT URI
  // ==========================================================

  static String get mailTo => 'mailto:$email';

  static String get tel => 'tel:$phone';

  static String get whatsappUrl =>
      'https://wa.me/${whatsapp.replaceAll('+', '')}';
}
