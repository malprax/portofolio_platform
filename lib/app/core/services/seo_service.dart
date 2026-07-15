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
        description: 'Explore software, Flutter, IoT, and robotics projects.',
        path: AppRoutes.projects,
      );
    }
    if (path == AppRoutes.about) {
      return const SeoMetadata(
        title: 'About — Aulia Sabril',
        description:
            'Learn about Aulia Sabril’s engineering experience and focus.',
        path: AppRoutes.about,
      );
    }
    if (path == AppRoutes.contact) {
      return const SeoMetadata(
        title: 'Contact — Aulia Sabril',
        description:
            'Contact Aulia Sabril about software, IoT, or research work.',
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
