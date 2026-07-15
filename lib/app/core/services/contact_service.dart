import '../config/site_config.dart';
import 'url_launcher_service.dart';

class ContactMessage {
  final String name;
  final String email;
  final String subject;
  final String message;

  const ContactMessage({
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
  });
}

enum ContactSubmissionResult { sent, emailClientOpened, failed }

abstract interface class ContactEndpointAdapter {
  Future<bool> submit(ContactMessage message);
}

typedef EmailLauncher =
    Future<bool> Function({
      required String email,
      String? subject,
      String? body,
    });

class ContactService {
  ContactService({
    ContactEndpointAdapter? endpointAdapter,
    EmailLauncher emailLauncher = UrlLauncherService.openEmail,
  }) : _endpointAdapter = endpointAdapter,
       _emailLauncher = emailLauncher;

  final ContactEndpointAdapter? _endpointAdapter;
  final EmailLauncher _emailLauncher;

  Future<ContactSubmissionResult> submit(ContactMessage message) async {
    if (SiteConfig.contactEndpoint.isNotEmpty && _endpointAdapter != null) {
      try {
        if (await _endpointAdapter.submit(message)) {
          return ContactSubmissionResult.sent;
        }
      } catch (_) {
        // A configured endpoint failure falls through to the honest mail fallback.
      }
    }

    final opened = await _emailLauncher(
      email: SiteConfig.email,
      subject: message.subject,
      body: 'From: ${message.name} <${message.email}>\n\n${message.message}',
    );
    return opened
        ? ContactSubmissionResult.emailClientOpened
        : ContactSubmissionResult.failed;
  }
}
