import 'package:url_launcher/url_launcher.dart';

final class UrlLauncherService {
  const UrlLauncherService._();

  static Future<void> openUrlInExternalApp(Uri url) async {
    final result = await canLaunchUrl(url);
    if (result) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Can\'t open this url');
    }
  }
}
