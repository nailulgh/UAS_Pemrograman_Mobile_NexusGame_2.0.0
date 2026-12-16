import 'package:url_launcher/url_launcher.dart';

typedef UrlOpener = Future<bool> Function(Uri);

final _invalidCharacters = RegExp(r'[\s\\\x00-\x1f\x7f]|%(?![0-9a-fA-F]{2})');

Uri? validGameWebsite(String raw) {
  final text = raw.trim();
  if (text.isEmpty || _invalidCharacters.hasMatch(text)) return null;
  final uri = Uri.tryParse(text);
  if (uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.host == '.' ||
      uri.host.contains('%')) {
    return null;
  }
  if (uri.hasPort && (uri.port <= 0 || uri.port > 65535)) return null;
  return uri;
}

Future<bool> openGameWebsite(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
