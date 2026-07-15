abstract class AppRoutes {
  static const home = '/';
  static const projects = '/projects';
  static const projectDetail = '/projects/:slug';
  static const about = '/about';
  static const contact = '/contact';
  static const logoExport = '/logo';

  static String projectDetailFor(String slug) {
    return projectDetail.replaceFirst(':slug', slug.trim());
  }
}
