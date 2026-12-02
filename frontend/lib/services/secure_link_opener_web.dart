import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'link_scheme_policy.dart';

Future<bool> openSecureExternalLink(String url) async {
  if (!isAllowedExternalLink(url)) {
    if (kDebugMode) debugPrint('Refused to open link with scheme: $url');
    return false;
  }
  web.window.open(url, '_blank', 'noopener,noreferrer');
  return true;
}
