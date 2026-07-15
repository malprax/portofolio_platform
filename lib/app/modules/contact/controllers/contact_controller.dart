import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/config/site_config.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/contact_service.dart';

enum ContactFormStatus { idle, submitting, success, error }

class ContactController extends GetxController {
  ContactController({
    ContactService? contactService,
    AnalyticsService? analytics,
  }) : _contactService = contactService ?? ContactService(),
       _analytics = analytics;

  final ContactService _contactService;
  final AnalyticsService? _analytics;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  final status = ContactFormStatus.idle.obs;
  final feedbackMessage = ''.obs;
  bool get isSubmitting => status.value == ContactFormStatus.submitting;

  String? validateName(String? value) =>
      (value?.trim().length ?? 0) < 2 ? 'Please enter your name.' : null;

  String? validateEmail(String? value) => GetUtils.isEmail(value?.trim() ?? '')
      ? null
      : 'Please enter a valid email address.';

  String? validateRequired(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  Future<void> submit() async {
    if (isSubmitting || formKey.currentState?.validate() != true) return;

    status.value = ContactFormStatus.submitting;
    feedbackMessage.value = '';
    try {
      final result = await _contactService.submit(
        ContactMessage(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          subject: subjectController.text.trim(),
          message: messageController.text.trim(),
        ),
      );
      if (result == ContactSubmissionResult.failed) {
        status.value = ContactFormStatus.error;
        feedbackMessage.value =
            'We could not open your email app. Please email ${SiteConfig.email} directly.';
        _track('contact_form_failed');
        return;
      }

      status.value = ContactFormStatus.success;
      feedbackMessage.value = result == ContactSubmissionResult.sent
          ? 'Thanks — your message has been sent.'
          : 'Your email app is ready. Send the prepared email to complete your message.';
      _track('contact_form_submitted', {'delivery': result.name});
    } catch (_) {
      status.value = ContactFormStatus.error;
      feedbackMessage.value =
          'Something went wrong. Please try again or email ${SiteConfig.email} directly.';
      _track('contact_form_failed');
    }
  }

  void _track(String event, [Map<String, String> parameters = const {}]) {
    final analytics =
        _analytics ??
        (Get.isRegistered<AnalyticsService>()
            ? Get.find<AnalyticsService>()
            : null);
    analytics?.track(event, parameters);
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    subjectController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
