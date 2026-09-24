import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../routes/app_routes.dart';
import '../../../../shared/layouts/page_section.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../controllers/home_controller.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../data/models/academic_metadata_model.dart';

class PddiktiSyncSection extends GetView<HomeController> {
  const PddiktiSyncSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Obx(() {
        final meta = controller.pddiktiMetadata.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section Header & Interactive Sync Controls
            _buildSectionHeader(),
            const SizedBox(height: AppSpacing.xl),

            if (meta == null) ...[
              _buildLoadingState(),
            ] else ...[
              // Official PDDikti Lecturer Verification Card
              _buildVerificationCard(meta),
              const SizedBox(height: AppSpacing.lg),

              // Category Tabs (Mengajar, Penelitian, Pengabdian, Publikasi, HKI)
              _buildCategoryTabs(meta),
              const SizedBox(height: AppSpacing.lg),

              // Active Tab Content Items
              _buildActiveTabItems(meta),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildSectionHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 860;

        final badgeAndTitle = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.4)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 14, color: Colors.greenAccent),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'KEMENDIKTI SAINTEK RI • PANGKALAN DATA PENDIDIKAN TINGGI (PDDIKTI)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Sinkronisasi Pangkalan Data Pendidikan Tinggi',
              style: TextStyle(
                color: Colors.white,
                fontSize: isDesktop ? 32 : 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Data tersinkronisasi resmi dari Pangkalan Data Pendidikan Tinggi (PDDikti) & SINTA. Pembaruan dan sinkronisasi data dikelola melalui Menu Profil Dosen.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: isDesktop ? 15 : 13,
                height: 1.5,
              ),
            ),
          ],
        );

        final syncControls = Column(
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF131D31),
                    side: const BorderSide(color: AppColors.primary, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  onPressed: () => Get.toNamed(AppRoutes.cvGenerator),
                  icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 18),
                  label: const Text(
                    'Cetak Dokumen PDF',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF131D31),
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  onPressed: () => Get.toNamed(AppRoutes.profile),
                  icon: const Icon(Icons.manage_accounts_outlined, color: AppColors.primary, size: 18),
                  label: const Text(
                    'Kelola di Menu Profil',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                  ),
                  onPressed: () => Get.toNamed(AppRoutes.pddiktiSync),
                  icon: const Icon(Icons.tune_rounded, color: Colors.white70, size: 16),
                  label: const Text(
                    'Portal Detail',
                    style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Obx(() {
              final lastSync = controller.lastSyncedTime.value;
              final formattedTime = _formatTimestamp(lastSync);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1526),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Terakhir Sinkron: $formattedTime',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );

        if (isDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 7, child: badgeAndTitle),
              const SizedBox(width: AppSpacing.xl),
              Expanded(flex: 5, child: syncControls),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            badgeAndTitle,
            const SizedBox(height: AppSpacing.md),
            syncControls,
          ],
        );
      },
    );
  }

  Widget _buildVerificationCard(AcademicMetadataModel meta) {
    final profile = meta.profile;
    final currentLecturer = Get.isRegistered<AuthService>() ? AuthService.to.currentLecturer.value : null;
    final isMatchingCurrent = currentLecturer != null && (currentLecturer.nidn == meta.nidn || meta.nidn.isEmpty);
    final fullName = (isMatchingCurrent && currentLecturer.fullName.isNotEmpty)
        ? currentLecturer.fullName
        : (profile?.fullName ?? (meta.fullName.isNotEmpty ? meta.fullName : 'Aulia Sabril, S.T., M.T.'));
    final university = (isMatchingCurrent && currentLecturer.universityName.isNotEmpty)
        ? currentLecturer.universityName
        : (profile?.universityName ?? 'Universitas Negeri Makassar');
    final studyProgram = (isMatchingCurrent && currentLecturer.studyProgram.isNotEmpty)
        ? currentLecturer.studyProgram
        : (profile?.studyProgram ?? 'Pendidikan Vokasional Mekatronika');
    final academicRank = (isMatchingCurrent && currentLecturer.academicRank.isNotEmpty)
        ? currentLecturer.academicRank
        : (profile?.academicRank ?? 'Lektor');
    final highestDegree = profile?.highestDegree ?? 'S2 - Magister Teknik (M.T.)';
    final employmentStatus = profile?.employmentStatus ?? 'Dosen Tetap';
    final activeStatus = profile?.activeStatus ?? 'Aktif';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar Profil Dosen
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;

              final profileHeader = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.15),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.6), width: 2),
                    ),
                    child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                fullName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Colors.greenAccent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    activeStatus.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.greenAccent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$university • $studyProgram',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _buildBadge('NIDN: ${meta.nidn}', Colors.blueAccent),
                            _buildBadge('SINTA ID: ${meta.sintaId}', Colors.tealAccent),
                            _buildBadge(employmentStatus, Colors.cyanAccent),
                            _buildBadge('Jabatan: $academicRank', Colors.amberAccent),
                            _buildBadge(highestDegree, Colors.purpleAccent),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final eduAndHomebase = Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF131D31),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.history_edu_rounded, color: Colors.white70, size: 15),
                        SizedBox(width: 6),
                        Text(
                          'Riwayat Pendidikan Terdaftar:',
                          style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (profile != null && profile.educationHistory.isNotEmpty)
                      ...profile.educationHistory.map(
                        (edu) => Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            edu.startsWith('•') ? edu : '• $edu',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11),
                          ),
                        ),
                      )
                    else ...[
                      Text(
                        '• S1: Universitas Hasanuddin - Sarjana Teknik (S.T) (2002 - 2008)',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '• S2: Teknik Mesin, Universitas Hasanuddin - Magister Teknik (M.T.) (2008 - 2011)',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11),
                      ),
                    ],
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: profileHeader),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: eduAndHomebase),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileHeader,
                  const SizedBox(height: 14),
                  eduAndHomebase,
                ],
              );
            },
          ),

          const SizedBox(height: 18),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),

          // Tri Dharma Metrics Bar
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 650;
              final counters = [
                _buildMiniStat('${meta.teachingHistories.length}', 'Riwayat MK (${meta.totalTeachingHours} SKS)', Colors.cyanAccent),
                _buildMiniStat('${meta.researches.length}', 'Penelitian PDDikti', Colors.blueAccent),
                _buildMiniStat('${meta.communityServices.length}', 'Pengabdian PkM', Colors.tealAccent),
                _buildMiniStat('${meta.publications.length}', 'Publikasi Karya', Colors.purpleAccent),
                _buildMiniStat('${meta.totalCitations}', 'Total Sitasi', Colors.amberAccent),
                _buildMiniStat('${meta.iprs.length}', 'HKI & Paten', Colors.greenAccent),
              ];

              if (isCompact) {
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceAround,
                  children: counters.map((c) => SizedBox(width: (constraints.maxWidth - 36) / 3, child: c)).toList(),
                );
              }

              return Row(
                children: counters.map((c) => Expanded(child: c)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildMiniStat(String count, String label, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.2),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs(AcademicMetadataModel meta) {
    return Obx(() {
      final active = controller.selectedPddiktiTab.value;
      return LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 880;

          final tabs = [
            (0, 'Riwayat Mengajar (${meta.teachingHistories.length})', Icons.menu_book_rounded),
            (1, 'Penelitian (${meta.researches.length})', Icons.science_outlined),
            (2, 'Pengabdian (${meta.communityServices.length})', Icons.volunteer_activism_outlined),
            (3, 'Publikasi (${meta.publications.length})', Icons.article_outlined),
            (4, 'HKI & Paten (${meta.iprs.length})', Icons.verified_outlined),
          ];

          if (isMobile) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tabs.map((t) {
                final isSelected = active == t.$1;
                return ChoiceChip(
                  label: Text(t.$2),
                  selected: isSelected,
                  avatar: Icon(t.$3, size: 16, color: isSelected ? Colors.white : Colors.white60),
                  selectedColor: AppColors.primary,
                  backgroundColor: const Color(0xFF0E1526),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) => controller.setPddiktiTab(t.$1),
                );
              }).toList(),
            );
          }

          return Row(
            children: tabs.map((t) {
              final isSelected = active == t.$1;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => controller.setPddiktiTab(t.$1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xFF0E1526),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t.$3, size: 16, color: isSelected ? AppColors.primary : Colors.white60),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              t.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      );
    });
  }

  Widget _buildActiveTabItems(AcademicMetadataModel meta) {
    return Obx(() {
      final tab = controller.selectedPddiktiTab.value;
      switch (tab) {
        case 0:
          return _buildPaginatedSection(
            items: meta.teachingHistories,
            builder: (paged) => _buildMengajarGrid(paged),
          );
        case 1:
          return _buildPaginatedSection(
            items: meta.researches,
            builder: (paged) => _buildPenelitianGrid(paged),
          );
        case 2:
          return _buildPaginatedSection(
            items: meta.communityServices,
            builder: (paged) => _buildPengabdianGrid(paged),
          );
        case 3:
          return _buildPaginatedSection(
            items: meta.publications,
            builder: (paged) => _buildPublikasiGrid(paged),
          );
        case 4:
          return _buildPaginatedSection(
            items: meta.iprs,
            builder: (paged) => _buildIprGrid(paged),
          );
        default:
          return const SizedBox.shrink();
      }
    });
  }

  Widget _buildPaginatedSection<T>({
    required List<T> items,
    required Widget Function(List<T> paginatedItems) builder,
  }) {
    if (items.isEmpty) {
      return _buildEmptyTabState('Belum ada data terdaftar di PDDikti.');
    }

    return Obx(() {
      final currentPage = controller.pddiktiCurrentPage.value;
      const pageSize = HomeController.pddiktiPageSize;
      final totalPages = (items.length / pageSize).ceil();
      final validPage = currentPage.clamp(1, totalPages > 0 ? totalPages : 1);

      final startIndex = (validPage - 1) * pageSize;
      final pageItems = items.skip(startIndex).take(pageSize).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          builder(pageItems),
          if (totalPages > 1) ...[
            const SizedBox(height: AppSpacing.xl),
            _buildPaginationControls(
              currentPage: validPage,
              totalPages: totalPages,
              totalItems: items.length,
              startIndex: startIndex + 1,
              endIndex: startIndex + pageItems.length,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildPaginationControls({
    required int currentPage,
    required int totalPages,
    required int totalItems,
    required int startIndex,
    required int endIndex,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 850;

          final infoText = Text(
            'Menampilkan $startIndex - $endIndex dari $totalItems item (Hal. $currentPage dari $totalPages)',
            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
          );

          final navButtons = Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  side: BorderSide(
                    color: currentPage > 1 ? AppColors.primary : Colors.white24,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: currentPage > 1 ? () => controller.setPddiktiPage(currentPage - 1) : null,
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  size: 12,
                  color: currentPage > 1 ? AppColors.primary : Colors.white24,
                ),
                label: Text(
                  'Sebelumnya',
                  style: TextStyle(
                    fontSize: 12,
                    color: currentPage > 1 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
              ...List.generate(totalPages, (index) {
                final pageNumber = index + 1;
                if (totalPages > 7) {
                  if (pageNumber > 1 &&
                      pageNumber < totalPages &&
                      (pageNumber < currentPage - 1 || pageNumber > currentPage + 1)) {
                    if (pageNumber == currentPage - 2 || pageNumber == currentPage + 2) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text('...', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      );
                    }
                    return const SizedBox.shrink();
                  }
                }

                final isCurrent = pageNumber == currentPage;
                return InkWell(
                  onTap: () => controller.setPddiktiPage(pageNumber),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isCurrent ? AppColors.primary : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isCurrent ? AppColors.primary : AppColors.border.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      '$pageNumber',
                      style: TextStyle(
                        color: isCurrent ? Colors.white : Colors.white70,
                        fontSize: 12,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  side: BorderSide(
                    color: currentPage < totalPages ? AppColors.primary : Colors.white24,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: currentPage < totalPages ? () => controller.setPddiktiPage(currentPage + 1) : null,
                icon: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: currentPage < totalPages ? AppColors.primary : Colors.white24,
                ),
                label: Text(
                  'Selanjutnya',
                  style: TextStyle(
                    fontSize: 12,
                    color: currentPage < totalPages ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                infoText,
                const SizedBox(height: 10),
                navButtons,
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: infoText),
              const SizedBox(width: 12),
              Flexible(child: navButtons),
            ],
          );
        },
      ),
    );
  }

  // 0. Riwayat Mengajar PDDikti
  Widget _buildMengajarGrid(List<TeachingHistoryMetadata> list) {
    if (list.isEmpty) {
      return _buildEmptyTabState('Belum ada riwayat mengajar terdaftar di PDDikti.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            mainAxisExtent: 160,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final item = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1526),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.cyanAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          item.semester,
                          style: const TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.courseCode,
                          style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amberAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${item.creditHours} SKS',
                          style: const TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    item.courseName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.groups_outlined, color: Colors.white54, size: 14),
                      const SizedBox(width: 5),
                      Text(
                        'Kelas: ${item.className}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const Spacer(),
                      const Icon(Icons.check_circle_outline_rounded, color: Colors.greenAccent, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        item.status,
                        style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 1. Penelitian (BIMA / Kedaireka Dikti)
  Widget _buildPenelitianGrid(List<ResearchMetadata> list) {
    if (list.isEmpty) {
      return _buildEmptyTabState('Belum ada data penelitian terverifikasi di BIMA/Simlitabmas.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            mainAxisExtent: 170,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final item = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1526),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.role,
                          style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (item.fundingAmount != null)
                        Text(
                          'Rp ${(item.fundingAmount! / 1000000).toStringAsFixed(0)} Juta',
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  Text(
                    item.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  Text(
                    'Skema: ${item.grantScheme}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 2. Pengabdian kepada Masyarakat (PkM - BIMA Dikti)
  Widget _buildPengabdianGrid(List<CommunityServiceMetadata> list) {
    if (list.isEmpty) {
      return _buildEmptyTabState('Belum ada data pengabdian masyarakat terverifikasi.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            mainAxisExtent: 160,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final item = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1526),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.tealAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Pengabdian (PkM)', style: TextStyle(color: Colors.tealAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Colors.white38, size: 13),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.partnerLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 3. Publikasi Ilmiah SINTA & Scopus
  Widget _buildPublikasiGrid(List<PublicationMetadata> list) {
    if (list.isEmpty) {
      return _buildEmptyTabState('Belum ada artikel publikasi terindeks SINTA atau Scopus.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            mainAxisExtent: 175,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final item = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1526),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purpleAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(item.indexingSource, style: const TextStyle(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.format_quote_rounded, color: Colors.amberAccent, size: 12),
                            const SizedBox(width: 2),
                            Text('${item.citationCount} Sitasi', style: const TextStyle(color: Colors.amberAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  Text(
                    item.journalOrConference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11, fontStyle: FontStyle.italic),
                  ),
                  if (item.doi != null)
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse('https://doi.org/${item.doi}');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      child: Text(
                        'DOI: https://doi.org/${item.doi}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.primary, fontSize: 10, decoration: TextDecoration.underline),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 4. HKI & Paten DJKI Kemenkumham
  Widget _buildIprGrid(List<IprMetadata> list) {
    if (list.isEmpty) {
      return _buildEmptyTabState('Belum ada rekam HKI atau Paten terdaftar di DJKI Kemenkumham.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            mainAxisExtent: 160,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final item = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1526),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(item.iprType, style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Text('${item.year}', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: Colors.white38, size: 13),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'No: ${item.registrationNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyTabState(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1526),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text(
              'Menghubungkan ke Pangkalan Data Pendidikan Tinggi...',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Belum pernah disinkronkan';
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final day = dt.day;
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day $month $year, $hour:$minute WITA';
  }
}
