import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/app/core/config/site_config.dart';
import 'package:portofolio_platform/app/core/services/analytics_service.dart';
import 'package:portofolio_platform/app/core/services/contact_service.dart';
import 'package:portofolio_platform/app/core/services/seo_service.dart';
import 'package:portofolio_platform/app/data/providers/project_provider.dart';
import 'package:portofolio_platform/app/data/repositories/project_repository.dart';
import 'package:portofolio_platform/app/modules/contact/controllers/contact_controller.dart';
import 'package:portofolio_platform/app/modules/projects/controllers/projects_controller.dart';

void main() {
  test('site configuration produces canonical URLs', () {
    expect(SiteConfig.baseUrl, isNot(contains('yourwebsite')));
    expect(
      SiteConfig.absoluteUrl('/projects'),
      '${SiteConfig.baseUrl}/projects',
    );
    expect(SiteConfig.email, contains('@'));
  });

  test('SEO metadata maps public routes and project slugs', () {
    final projects = SeoService.forRoute('/projects?category=Flutter');
    expect(projects.title, contains('Projects'));
    expect(projects.canonicalUrl, '${SiteConfig.baseUrl}/projects');
    expect(SeoService.forRoute('/about').path, '/about');
    expect(SeoService.forRoute('/contact').path, '/contact');
    expect(SeoService.forRoute('/').title, contains('Applied Researcher'));
    expect(SeoService.forRoute('/about').description, contains('lecturer'));
  });

  test('analytics records and delivers enabled events', () async {
    final adapter = InMemoryAnalyticsAdapter();
    final analytics = AnalyticsService(adapter: adapter, enabled: true);
    analytics.trackScreen('/projects');
    analytics.track('project_opened', {'slug': 'kavela'});
    await Future<void>.delayed(Duration.zero);

    expect(analytics.events, hasLength(2));
    expect(adapter.events, hasLength(2));
    expect(analytics.events.last.parameters['slug'], 'kavela');
  });

  test('disabled analytics records and sends nothing', () async {
    final adapter = InMemoryAnalyticsAdapter();
    final analytics = AnalyticsService(adapter: adapter, enabled: false);
    analytics.track('external_link_clicked');
    await Future<void>.delayed(Duration.zero);
    expect(analytics.events, isEmpty);
    expect(adapter.events, isEmpty);
  });

  test('analytics adapter failure is isolated', () async {
    final analytics = AnalyticsService(
      adapter: _FailingAnalyticsAdapter(),
      enabled: true,
    );
    analytics.track('contact_form_failed');
    await Future<void>.delayed(Duration.zero);
    expect(analytics.events.single.name, 'contact_form_failed');
  });

  test('contact service reports honest email success and failure', () async {
    final success = ContactService(
      emailLauncher: ({required email, subject, body}) async => true,
    );
    final failure = ContactService(
      emailLauncher: ({required email, subject, body}) async => false,
    );
    expect(
      await success.submit(_message),
      ContactSubmissionResult.emailClientOpened,
    );
    expect(await failure.submit(_message), ContactSubmissionResult.failed);
  });

  testWidgets(
    'contact validates, succeeds, and prevents duplicate submission',
    (tester) async {
      final pending = Completer<bool>();
      var launches = 0;
      final controller = ContactController(
        contactService: ContactService(
          emailLauncher: ({required email, subject, body}) {
            launches++;
            return pending.future;
          },
        ),
        analytics: AnalyticsService(enabled: true),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: controller.formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.nameController,
                    validator: controller.validateName,
                  ),
                  TextFormField(
                    controller: controller.emailController,
                    validator: controller.validateEmail,
                  ),
                  TextFormField(
                    controller: controller.subjectController,
                    validator: controller.validateRequired,
                  ),
                  TextFormField(
                    controller: controller.messageController,
                    validator: controller.validateRequired,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await controller.submit();
      await tester.pump();
      expect(find.text('Please enter your name.'), findsOneWidget);

      controller.nameController.text = 'Aulia';
      controller.emailController.text = 'contact@auliasabril.com';
      controller.subjectController.text = 'Project';
      controller.messageController.text = 'Hello';
      final first = controller.submit();
      final duplicate = controller.submit();
      expect(controller.isSubmitting, isTrue);
      expect(launches, 1);
      pending.complete(true);
      await Future.wait([first, duplicate]);
      expect(controller.status.value, ContactFormStatus.success);
      expect(launches, 1);
      controller.onClose();
    },
  );

  test('contact validators reject incomplete input', () {
    final controller = ContactController();
    expect(controller.validateName(''), isNotNull);
    expect(controller.validateName('Aulia'), isNull);
    expect(controller.validateEmail('invalid'), isNotNull);
    expect(controller.validateEmail('contact@auliasabril.com'), isNull);
    expect(controller.validateRequired('  '), isNotNull);
    controller.onClose();
  });

  test('projects controller exposes recoverable error state', () async {
    final controller = ProjectsController(
      repository: ProjectRepository(provider: _FailingProjectProvider()),
    );
    await controller.loadProjects();
    expect(controller.isLoading.value, isFalse);
    expect(controller.projects, isEmpty);
    expect(controller.errorMessage.value, 'Failed to load projects.');
  });
}

const _message = ContactMessage(
  name: 'Aulia',
  email: 'contact@auliasabril.com',
  subject: 'Project',
  message: 'Hello',
);

class _FailingAnalyticsAdapter implements AnalyticsAdapter {
  @override
  Future<void> send(AnalyticsEvent event) =>
      Future.error(StateError('offline'));
}

class _FailingProjectProvider extends ProjectProvider {
  @override
  Future<List<Map<String, dynamic>>> fetchProjects() {
    throw StateError('simulated project failure');
  }
}
