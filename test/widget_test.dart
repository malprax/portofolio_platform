import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:portofolio_platform/app/data/models/project_model.dart';
import 'package:portofolio_platform/app/modules/projects/widgets/project_technology.dart';
import 'package:portofolio_platform/app/modules/projects/widgets/project_card/project_card.dart';
import 'package:portofolio_platform/app/routes/app_routes.dart';
import 'package:portofolio_platform/app/modules/about/views/about_view.dart';
import 'package:portofolio_platform/app/modules/about/controllers/about_controller.dart';
import 'package:portofolio_platform/app/data/models/professional_area_model.dart';
import 'package:portofolio_platform/app/data/models/professional_profile_model.dart';
import 'package:portofolio_platform/app/data/providers/academic_content_provider.dart';
import 'package:portofolio_platform/app/data/repositories/academic_content_repository.dart';
import 'package:portofolio_platform/main.dart';

void main() {
  testWidgets('Portfolio app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const PortfolioApp());

    // Menunggu simulasi respons backend dari ProjectProvider.
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Aulia Sabril'), findsWidgets);
    expect(
      find.textContaining('Lecturer and Applied Researcher'),
      findsOneWidget,
    );
    expect(find.text('Research & Professional Areas'), findsOneWidget);
    expect(find.text('Featured Projects'), findsOneWidget);
    expect(find.text('Selected Publications'), findsOneWidget);
    expect(find.text('Teaching & Academic Engagement'), findsOneWidget);
    expect(find.text('Publication records are being prepared'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('project card navigates with its dynamic slug', (
    WidgetTester tester,
  ) async {
    Get.reset();
    Get.testMode = true;
    const project = ProjectModel(
      id: 'kavela',
      slug: 'kavela',
      title: 'Kavela',
      subtitle: 'Spatial Platform',
      shortDescription: 'Interactive maps',
      description: '',
      category: 'Spatial Technology',
      status: 'In Development',
      year: 2026,
      problem: '',
      solution: '',
      result: '',
      architectureDescription: '',
    );

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(
            name: '/',
            page: () => Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: ProjectCard(
                    project: project,
                    onTap: () =>
                        Get.toNamed(AppRoutes.projectDetailFor(project.slug)),
                  ),
                ),
              ),
            ),
          ),
          GetPage(
            name: AppRoutes.projectDetail,
            page: () => Scaffold(body: Text(Get.parameters['slug'] ?? '')),
          ),
        ],
      ),
    );

    await tester.tap(find.text('Kavela'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, '/projects/kavela');
    expect(find.text('kavela'), findsOneWidget);
  });

  testWidgets('About page uses academic content without dummy actions', (
    WidgetTester tester,
  ) async {
    Get.reset();
    final controller = AboutController(
      repository: AcademicContentRepository(
        provider: AcademicContentProvider(),
      ),
      loadOnInit: false,
    );
    controller.profile.value = const ProfessionalProfileModel(
      fullName: 'Aulia Sabril',
      academicTitle: 'Lecturer and Applied Researcher',
      professionalTitle: 'Software Engineer',
      biography: 'Verified biography',
    );
    controller.researchAreas.value = const [
      ProfessionalAreaModel(
        id: 'artificial-intelligence',
        title: 'Artificial Intelligence',
        description: 'Applied intelligent systems.',
      ),
    ];
    Get.put<AboutController>(controller);
    await tester.pumpWidget(const GetMaterialApp(home: AboutView()));
    await tester.pump();

    expect(find.text("Hi, I'm Aulia Sabril."), findsOneWidget);
    expect(find.text('Artificial Intelligence'), findsOneWidget);
    expect(find.text('Download CV'), findsNothing);
    expect(find.widgetWithText(TextButton, 'GitHub'), findsNothing);
    expect(find.widgetWithText(TextButton, 'LinkedIn'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    Get.reset();
  });

  testWidgets('project technology renders architecture placeholder', (
    WidgetTester tester,
  ) async {
    const project = ProjectModel(
      id: 'placeholder',
      slug: 'placeholder',
      title: 'Placeholder',
      subtitle: '',
      shortDescription: '',
      description: '',
      category: '',
      status: '',
      year: 2026,
      problem: '',
      solution: '',
      result: '',
      architectureDescription: 'Architecture description',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectTechnology(project: project),
          ),
        ),
      ),
    );

    expect(find.text('Architecture diagram coming soon'), findsOneWidget);
  });
}
