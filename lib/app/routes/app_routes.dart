// ignore_for_file: constant_identifier_names

abstract class AppRoutes {
  static const home = '/';
  static const landing = '/landing';
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';
  static const portfolioCrud = '/portfolio-crud';
  static const pddiktiSync = '/pddikti-sync';
  static const cvGenerator = '/cv-generator';
  static const payment = '/payment';
  static const accreditationB2B = '/accreditation-b2b';
  static const projects = '/projects';
  static const projectDetail = '/projects/:slug';
  static const about = '/about';
  static const contact = '/contact';
  static const logoExport = '/logo';

  static String projectDetailFor(String slug) {
    return projectDetail.replaceFirst(':slug', slug.trim());
  }
}

/// Alias konvensi huruf kapital (PostGetX standard)
abstract class Routes {
  static const HOME = AppRoutes.home;
  static const LANDING = AppRoutes.landing;
  static const LOGIN = AppRoutes.login;
  static const REGISTER = AppRoutes.register;
  static const PROFILE = AppRoutes.profile;
  static const PORTFOLIO_CRUD = AppRoutes.portfolioCrud;
  static const PDDIKTI_SYNC = AppRoutes.pddiktiSync;
  static const CV_GENERATOR = AppRoutes.cvGenerator;
  static const PAYMENT = AppRoutes.payment;
  static const ACCREDITATION_B2B = AppRoutes.accreditationB2B;
  static const PROJECTS = AppRoutes.projects;
  static const PROJECT_DETAIL = AppRoutes.projectDetail;
  static const ABOUT = AppRoutes.about;
  static const CONTACT = AppRoutes.contact;
  static const LOGO_EXPORT = AppRoutes.logoExport;
}
