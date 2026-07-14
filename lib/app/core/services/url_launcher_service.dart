import 'package:url_launcher/url_launcher.dart';

class UrlLauncherService {
  UrlLauncherService._();

  static Future<bool> openUrl(
    String rawUrl, {
    LaunchMode mode = LaunchMode.platformDefault,
  }) async {
    final value = rawUrl.trim();

    if (value.isEmpty) {
      return false;
    }

    final uri = Uri.tryParse(value);

    if (uri == null || !uri.hasScheme) {
      return false;
    }

    try {
      return await launchUrl(uri, mode: mode, webOnlyWindowName: '_blank');
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openWebsite(String url) {
    return openUrl(url, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openGitHub(String url) {
    return openWebsite(url);
  }

  static Future<bool> openLinkedIn(String url) {
    return openWebsite(url);
  }

  static Future<bool> openDemo(String url) {
    return openWebsite(url);
  }

  static Future<bool> openCv(String url) {
    return openWebsite(url);
  }

  static Future<bool> openEmail({
    required String email,
    String? subject,
    String? body,
  }) {
    final query = _encodeQueryParameters({
      if (subject != null && subject.trim().isNotEmpty)
        'subject': subject.trim(),
      if (body != null && body.trim().isNotEmpty) 'body': body.trim(),
    });

    final uri = Uri(
      scheme: 'mailto',
      path: email.trim(),
      query: query.isEmpty ? null : query,
    );

    return openUrl(uri.toString());
  }

  static Future<bool> openPhone(String phone) {
    final uri = Uri(scheme: 'tel', path: phone.trim());

    return openUrl(uri.toString());
  }

  static Future<bool> openWhatsApp({required String phone, String? message}) {
    final normalizedPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (normalizedPhone.isEmpty) {
      return Future.value(false);
    }

    final uri = Uri.https(
      'wa.me',
      '/$normalizedPhone',
      message == null || message.trim().isEmpty
          ? null
          : {'text': message.trim()},
    );

    return openWebsite(uri.toString());
  }

  static String _encodeQueryParameters(Map<String, String> parameters) {
    return parameters.entries
        .map(
          (entry) =>
              '${Uri.encodeComponent(entry.key)}='
              '${Uri.encodeComponent(entry.value)}',
        )
        .join('&');
  }
}
