import 'package:url_launcher/url_launcher.dart';

class LinkService {
  // Returns true if the link opened, false if it could not.
  Future<bool> open(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}