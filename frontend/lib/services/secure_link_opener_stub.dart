import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'link_scheme_policy.dart';

Future<bool> openSecureExternalLink(String url) async {
  if (!isAllowedExternalLink(url)) {
    if (kDebugMode) debugPrint('Refused to open link with scheme: $url');
    return false;
  }
  return launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
}
