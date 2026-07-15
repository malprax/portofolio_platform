import '../config/site_config.dart';

class AppLinks {
  AppLinks._();

  // ==========================================================
  // PERSONAL
  // ==========================================================

  static const fullName = 'Aulia Sabril';

  static const email = SiteConfig.email;

  static const phone = SiteConfig.phone;

  static const whatsapp = SiteConfig.whatsapp;

  static const location = 'Makassar, Indonesia';

  // ==========================================================
  // WEBSITE
  // ==========================================================

  static const website = SiteConfig.baseUrl;

  static const portfolio = website;

  static const blog = '$website/blog';

  // ==========================================================
  // SOCIAL
  // ==========================================================

  static const github = SiteConfig.github;

  static const linkedin = SiteConfig.linkedin;

  static const googleScholar = SiteConfig.googleScholar;

  // ==========================================================
  // DOCUMENTS
  // ==========================================================

  static const cv = '$website/files/cv.pdf';

  static const resume = cv;

  // ==========================================================
  // COMPANY
  // ==========================================================

  static const company = SiteConfig.companyName;

  static const companyWebsite = SiteConfig.companyWebsite;

  // ==========================================================
  // CONTACT URI
  // ==========================================================

  static String get mailTo => 'mailto:$email';

  static String get tel => 'tel:$phone';

  static String get whatsappUrl =>
      'https://wa.me/${whatsapp.replaceAll('+', '')}';
}
