/// Schemes the site will hand to the browser or OS. Anything else (for
/// example `javascript:` or `data:`) is refused before it reaches
/// `window.open` or `launchUrl`.
const Set<String> allowedExternalLinkSchemes = {'http', 'https', 'mailto'};

bool isAllowedExternalLink(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return false;
  return allowedExternalLinkSchemes.contains(uri.scheme.toLowerCase());
}
