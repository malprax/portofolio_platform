// ignore_for_file: constant_identifier_names

import 'package:get/get.dart';

import '../middleware/feature_gate_middleware.dart';
import '../modules/about/bindings/about_binding.dart';
import '../modules/about/views/about_view.dart';
import '../modules/accreditation_b2b/bindings/accreditation_b2b_binding.dart';
import '../modules/accreditation_b2b/views/accreditation_b2b_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/contact/bindings/contact_binding.dart';
import '../modules/contact/views/contact_view.dart';
import '../modules/cv_generator/bindings/cv_generator_binding.dart';
import '../modules/cv_generator/views/cv_generator_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/landing/bindings/landing_binding.dart';
import '../modules/landing/views/landing_view.dart';
import '../modules/logo_export/bindings/logo_export_binding.dart';
import '../modules/logo_export/views/logo_export_view.dart';
import '../modules/payment/bindings/payment_binding.dart';
import '../modules/payment/views/payment_view.dart';
import '../modules/pddikti_sync/bindings/pddikti_sync_binding.dart';
import '../modules/pddikti_sync/views/pddikti_sync_view.dart';
import '../modules/portfolio_crud/bindings/portfolio_crud_binding.dart';
import '../modules/portfolio_crud/views/portfolio_crud_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/projects/bindings/project_detail_binding.dart';
import '../modules/projects/bindings/projects_binding.dart';
import '../modules/projects/views/project_detail_view.dart';
import '../modules/projects/views/projects_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.home;
  static const INITIAL = Routes.HOME;

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.landing,
      page: () => const LandingView(),
      binding: LandingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      middlewares: [FeatureGateMiddleware(requireLogin: true)],
    ),
    GetPage(
      name: AppRoutes.portfolioCrud,
      page: () => const PortfolioCrudView(),
      binding: PortfolioCrudBinding(),
      middlewares: [FeatureGateMiddleware(isProRequired: true)],
    ),
    GetPage(
      name: AppRoutes.pddiktiSync,
      page: () => const PddiktiSyncView(),
      binding: PddiktiSyncBinding(),
    ),
    GetPage(
      name: AppRoutes.cvGenerator,
      page: () => const CvGeneratorView(),
      binding: CvGeneratorBinding(),
      middlewares: [FeatureGateMiddleware(isProRequired: true)],
    ),
    GetPage(
      name: AppRoutes.accreditationB2B,
      page: () => const AccreditationB2bView(),
      binding: AccreditationB2bBinding(),
      middlewares: [FeatureGateMiddleware(isB2BTaskforceRequired: true)],
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const PaymentView(),
      binding: PaymentBinding(),
    ),
    GetPage(
      name: AppRoutes.projects,
      page: () => const ProjectsView(),
      binding: ProjectsBinding(),
    ),
    GetPage(
      name: AppRoutes.projectDetail,
      page: () => const ProjectDetailView(),
      binding: ProjectDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.about,
      page: () => const AboutView(),
      binding: AboutBinding(),
    ),
    GetPage(
      name: AppRoutes.contact,
      page: () => const ContactView(),
      binding: ContactBinding(),
    ),
    GetPage(
      name: AppRoutes.logoExport,
      page: () => const LogoExportView(),
      binding: LogoExportBinding(),
    ),
  ];

  static List<GetPage> get routes => pages;
}
