import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/url_launcher_service.dart';
import '../../../data/models/project_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layouts/page_section.dart';
import '../../../shared/layouts/portfolio_page.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../controllers/projects_controller.dart';
import '../widgets/project_filter.dart';
import '../widgets/project_grid.dart';
import '../widgets/project_header.dart';
import '../controllers/project_detail_controller.dart';

class ProjectsView extends StatefulWidget {
  const ProjectsView({super.key});

  @override
  State<ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<ProjectsView> {
  late final ProjectsController controller;
  late final TextEditingController searchController;

  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();

    controller = Get.find<ProjectsController>();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> _buildCategories(List<ProjectModel> projects) {
    final categories =
        projects
            .map((project) => project.category.trim())
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return ['All', ...categories];
  }

  List<ProjectModel> _filterProjects(List<ProjectModel> projects) {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    return projects.where((project) {
      final matchesCategory =
          selectedCategory == 'All' || project.category == selectedCategory;

      final matchesSearch =
          normalizedQuery.isEmpty ||
          project.title.toLowerCase().contains(normalizedQuery) ||
          project.subtitle.toLowerCase().contains(normalizedQuery) ||
          project.shortDescription.toLowerCase().contains(normalizedQuery) ||
          project.category.toLowerCase().contains(normalizedQuery) ||
          project.status.toLowerCase().contains(normalizedQuery) ||
          project.technologies.any(
            (technology) => technology.toLowerCase().contains(normalizedQuery),
          );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _handleSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
  }

  void _handleCategoryChanged(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  void _clearFilters() {
    searchController.clear();

    setState(() {
      searchQuery = '';
      selectedCategory = 'All';
    });
  }

  Future<void> _openProject(ProjectModel project) async {
    final route = AppRoutes.projectDetail.replaceFirst(':slug', project.slug);

    if (Get.isRegistered<ProjectDetailController>()) {
      await Get.delete<ProjectDetailController>(force: true);
    }

    Get.toNamed(route);
  }

  Future<void> _openSource(ProjectModel project) async {
    final url = project.githubUrl;

    if (url == null || url.trim().isEmpty) {
      return;
    }

    final opened = await UrlLauncherService.openGitHub(url);

    if (!opened && mounted) {
      _showMessage('Source code could not be opened.');
    }
  }

  Future<void> _openDemo(ProjectModel project) async {
    final url = project.demoUrl;

    if (url == null || url.trim().isEmpty) {
      return;
    }

    final opened = await UrlLauncherService.openDemo(url);

    if (!opened && mounted) {
      _showMessage('Live demo could not be opened.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PortfolioPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProjectHeader(),
          _ProjectsContent(
            controller: controller,
            searchController: searchController,
            searchQuery: searchQuery,
            selectedCategory: selectedCategory,
            buildCategories: _buildCategories,
            filterProjects: _filterProjects,
            onSearchChanged: _handleSearchChanged,
            onCategoryChanged: _handleCategoryChanged,
            onClearFilters: _clearFilters,
            onProjectTap: _openProject,
            onSourceTap: _openSource,
            onDemoTap: _openDemo,
          ),
          const _ProjectsCallToAction(),
        ],
      ),
    );
  }
}

class _ProjectsContent extends StatelessWidget {
  final ProjectsController controller;
  final TextEditingController searchController;
  final String searchQuery;
  final String selectedCategory;

  final List<String> Function(List<ProjectModel>) buildCategories;
  final List<ProjectModel> Function(List<ProjectModel>) filterProjects;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<ProjectModel> onProjectTap;
  final ValueChanged<ProjectModel> onSourceTap;
  final ValueChanged<ProjectModel> onDemoTap;

  const _ProjectsContent({
    required this.controller,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.buildCategories,
    required this.filterProjects,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onClearFilters,
    required this.onProjectTap,
    required this.onSourceTap,
    required this.onDemoTap,
  });

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        top: 0,
        bottom: AppSpacing.section,
      ),
      child: Obx(() {
        final projects = controller.projects.toList();

        if (projects.isEmpty) {
          return const _EmptyProjectsState();
        }

        final categories = buildCategories(projects);
        final filteredProjects = filterProjects(projects);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProjectFilter(
              searchController: searchController,
              searchQuery: searchQuery,
              selectedCategory: selectedCategory,
              categories: categories,
              onSearchChanged: onSearchChanged,
              onCategoryChanged: onCategoryChanged,
              onClear: onClearFilters,
            ),
            const SizedBox(height: AppSpacing.xxl),
            _ProjectsResultHeader(
              totalProjects: projects.length,
              visibleProjects: filteredProjects.length,
              hasActiveFilter:
                  searchQuery.trim().isNotEmpty || selectedCategory != 'All',
            ),
            const SizedBox(height: AppSpacing.lg),
            ProjectGrid(
              projects: filteredProjects,
              onProjectTap: onProjectTap,
              onSourceTap: onSourceTap,
              onDemoTap: onDemoTap,
            ),
          ],
        );
      }),
    );
  }
}

class _ProjectsResultHeader extends StatelessWidget {
  final int totalProjects;
  final int visibleProjects;
  final bool hasActiveFilter;

  const _ProjectsResultHeader({
    required this.totalProjects,
    required this.visibleProjects,
    required this.hasActiveFilter,
  });

  @override
  Widget build(BuildContext context) {
    final text = hasActiveFilter
        ? '$visibleProjects of $totalProjects projects'
        : '$totalProjects projects';

    return Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (hasActiveFilter)
          const Text(
            'Filtered results',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _EmptyProjectsState extends StatelessWidget {
  const _EmptyProjectsState();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_open_rounded,
                size: 32,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No projects available yet',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Project data will appear here after it has been loaded.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectsCallToAction extends StatelessWidget {
  const _ProjectsCallToAction();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      padding: const EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        top: AppSpacing.xxl,
        bottom: AppSpacing.section,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .08),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: .25),
                ),
              ),
              child: const Icon(
                Icons.handshake_outlined,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Interested in working together?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(
                'I build scalable software platforms for startups, enterprises, universities, research institutions, and growing organizations.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Start a Project',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => Get.toNamed(AppRoutes.contact),
            ),
          ],
        ),
      ),
    );
  }
}
