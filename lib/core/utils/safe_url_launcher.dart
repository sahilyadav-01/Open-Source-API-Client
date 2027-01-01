import 'package:url_launcher/url_launcher.dart';

Future<void> launchSafeExternalUrl(String? rawUrl) async {
  if (rawUrl == null || rawUrl.trim().isEmpty) return;
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return;
  }
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
