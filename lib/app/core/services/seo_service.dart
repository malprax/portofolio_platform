import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../config/site_config.dart';
import 'seo_platform.dart';

class SeoMetadata {
  final String title;
  final String description;
  final String path;
  final String type;

  const SeoMetadata({
    required this.title,
    required this.description,
    required this.path,
    this.type = 'website',
  });

  String get canonicalUrl => SiteConfig.absoluteUrl(path);
}

class SeoService extends GetxService {
  static SeoMetadata forRoute(String route) {
    final path = Uri.tryParse(route)?.path ?? route;
    if (path == AppRoutes.projects) {
      return const SeoMetadata(
        title: 'Projects — Aulia Sabril',
        description:
            'Explore selected software engineering, Flutter, SaaS, IoT, AI, and robotics projects by Aulia Sabril.',
        path: AppRoutes.projects,
      );
    }
    if (path == AppRoutes.about) {
      return const SeoMetadata(
        title: 'About — Aulia Sabril',
        description:
            'Learn about Aulia Sabril’s work as a lecturer, software engineer, and applied researcher.',
        path: AppRoutes.about,
      );
    }
    if (path == AppRoutes.contact) {
      return const SeoMetadata(
        title: 'Contact — Aulia Sabril',
        description:
            'Contact Aulia Sabril about academic collaboration, applied research, software development, or industry partnerships.',
        path: AppRoutes.contact,
      );
    }
    return const SeoMetadata(
      title: SiteConfig.defaultTitle,
      description: SiteConfig.defaultDescription,
      path: AppRoutes.home,
    );
  }

  void updateForRoute(String route) => apply(forRoute(route));

  void updateForProject({
    required String slug,
    required String title,
    required String description,
    String? imagePath,
  }) {
    apply(
      SeoMetadata(
        title: '$title — ${SiteConfig.siteName}',
        description: description,
        path: AppRoutes.projectDetailFor(slug),
        type: 'article',
      ),
      imageUrl: imagePath == null ? null : SiteConfig.absoluteUrl(imagePath),
    );
  }

  void apply(SeoMetadata metadata, {String? imageUrl}) {
    applySeoToDocument(
      title: metadata.title,
      description: metadata.description,
      canonicalUrl: metadata.canonicalUrl,
      imageUrl: imageUrl ?? SiteConfig.openGraphImageUrl,
      type: metadata.type,
    );
  }
}
