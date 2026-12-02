import 'secure_link_opener_stub.dart'
    if (dart.library.js_interop) 'secure_link_opener_web.dart' as impl;

export 'link_scheme_policy.dart' show isAllowedExternalLink;

/// Opens [url] in a new tab (web) or the external app (other platforms).
/// Only http, https and mailto links are opened; others resolve to `false`.
Future<bool> openSecureExternalLink(String url) {
  return impl.openSecureExternalLink(url);
}
