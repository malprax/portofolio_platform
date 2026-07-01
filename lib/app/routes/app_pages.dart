import 'package:get/get.dart';

import '../modules/home/views/home_view.dart';
import '../modules/projects/views/projects_view.dart';
import '../modules/contact/views/contact_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.home, page: () => const HomeView()),
    GetPage(name: AppRoutes.projects, page: () => const ProjectsView()),
    GetPage(name: AppRoutes.about, page: () => const AboutView()),
    GetPage(name: AppRoutes.contact, page: () => const ContactView()),
  ];
}
