import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../shared/layouts/page_section.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_title.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../controllers/home_controller.dart';

class PublicationsSection extends GetView<HomeController> {
  const PublicationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PageSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'Selected Publications',
              subtitle: 'Academic publication records and proceedings.',
            ),
            const SizedBox(height: AppSpacing.xl),
            if (controller.publications.isEmpty)
              const AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Publication records are being prepared',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'Verified publication details will be added as the academic record is consolidated.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ...controller.publications.map(
                (publication) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          publication.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          [
                            publication.venue,
                            publication.publicationType,
                            publication.status,
                          ].where((value) => value.isNotEmpty).join(' • '),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
